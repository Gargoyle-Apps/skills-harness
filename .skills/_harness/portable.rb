#!/usr/bin/env ruby
# Optional, local-only Agent Skills validator and directory exporter.
require 'date'
require 'fileutils'
require 'json'
require 'pathname'
require 'yaml'

module Portable
  extend self

  USAGE = <<~HELP
    Usage: ruby portable.rb validate SKILL_DIR...
           ruby portable.rb export NEW_DIRECTORY SKILL_DIR...
    Validate strict frontmatter or stage portable copies and required siblings.
    Use real skill directories. See portable.md for scope and limitations.
  HELP
  STANDARD = %w[name description license compatibility metadata allowed-tools].freeze
  EXTENSIONS = %w[version triggers dependencies upstream].freeze
  RESOURCES = %w[assets scripts references].freeze
  # Reject likely private files, backup copies and local build state. This is
  # a path policy. A human must still review the contents before distribution.
  UNSAFE = %r{
    \A\. | [[:cntrl:]\\:] | \A(?:node_modules|__pycache__|SKILL\.md)\z |
    (?:\A|[._-])(?:credentials?|secrets?|passwords?|tokens?|id_rsa|id_ed25519)(?:[._-]|\z) |
    (?:~|\.(?:bak|swp|pem|key|p12|pfx|keystore|env))\z
  }ix

  class Invalid < StandardError; end

  def path(raw)
    raise Invalid, 'unsafe path' if raw.empty? || raw.split('/').include?('..') || raw.match?(/[[:cntrl:]\\]/)
    target = Pathname(File.absolute_path(raw))
    target.ascend do |part|
      next unless part.symlink?
      # On macOS mktemp normally returns a path under /var or /tmp.
      next if %w[/tmp /var].include?(part.to_s) && part.realpath.to_s == "/private#{part}"
      raise Invalid, 'symlink detected, use the real directory'
    end
    target
  end

  def valid_name?(name)
    name.is_a?(String) && name.length <= 64 && name.match?(/\A[a-z0-9]+(?:-[a-z0-9]+)*\z/)
  end

  def parse_header(text)
    # Psych otherwise accepts duplicate keys and silently keeps the last.
    stream = YAML.parse_stream(text)
    raise Invalid, 'expected one YAML document' unless stream.children.size == 1
    stream.each do |node|
      raise Invalid, 'unsupported YAML tag or anchor' if node.tag || (node.respond_to?(:anchor) && node.anchor)
      next unless node.mapping?
      keys = node.children.each_slice(2).map(&:first)
      raise Invalid, 'expected scalar YAML keys' unless keys.all?(&:scalar?)
      names = keys.map(&:value)
      raise Invalid, 'duplicate or merged YAML keys' if names.uniq != names || names.include?('<<')
    end
    fields = YAML.safe_load(text, permitted_classes: [Date], aliases: false)
    raise Invalid, 'expected a frontmatter mapping' unless fields.is_a?(Hash)
    fields
  rescue Psych::Exception, ArgumentError
    raise Invalid, 'invalid or unsupported YAML'
  end

  def read_skill(dir, exporting: false)
    name = dir.basename.to_s
    raise Invalid, 'invalid skill directory name' unless valid_name?(name)
    file = dir + 'SKILL.md'
    stat = file.lstat
    raise Invalid, "#{name}: expected a regular SKILL.md" unless stat.file? && stat.nlink == 1
    text = file.binread.force_encoding('UTF-8')
    match = text.valid_encoding? && text.match(/\A---[ \t]*\r?\n(.*?)^---[ \t]*\r?\n(.*)\z/m)
    raise Invalid, "#{name}: expected UTF-8 frontmatter and body" unless match && !match[2].strip.empty?
    fields = parse_header(match[1])
    extra = fields.keys - STANDARD
    raise Invalid, "#{name}: unknown frontmatter field" unless (extra - EXTENSIONS).empty?
    unless exporting || extra.empty?
      raise Invalid, "#{name}: harness fields #{extra.join(', ')} require export"
    end
    raise Invalid, "#{name}: name does not match directory" unless fields['name'] == name
    { 'description' => 1024, 'compatibility' => 500, 'license' => nil, 'allowed-tools' => nil }.each do |key, max|
      next unless key == 'description' || fields.key?(key)
      value = fields[key]
      unless value.is_a?(String) && !value.strip.empty? && (!max || value.length <= max)
        raise Invalid, "#{name}: invalid #{key}"
      end
    end
    raise Invalid, "#{name}: angle brackets in description" if fields['description'].match?(/[<>]/)
    metadata = fields.fetch('metadata', {})
    unless metadata.is_a?(Hash) && metadata.all? { |k, v| k.is_a?(String) && v.is_a?(String) }
      raise Invalid, "#{name}: metadata must map strings to strings"
    end
    [fields, match[2]]
  end

  def resources(dir, relative = '')
    (dir + relative).children.sort.flat_map do |file|
      name = file.basename.to_s
      next [] if relative.empty? && name == 'SKILL.md'
      rel = relative.empty? ? name : File.join(relative, name)
      stat = file.lstat
      if relative.empty? && !(RESOURCES.include?(name) && stat.directory?)
        raise Invalid, 'only SKILL.md, assets/, scripts/ and references/ can be exported'
      end
      raise Invalid, 'unsafe resource name' if UNSAFE.match?(name)
      if stat.directory?
        resources(dir, rel)
      elsif stat.file? && stat.nlink == 1
        [rel]
      else
        raise Invalid, 'linked or special resource file'
      end
    end
  end

  def collect(dir, packages, chain = [])
    name = dir.basename.to_s
    raise Invalid, 'dependency cycle' if chain.include?(name)
    if packages.key?(name)
      raise Invalid, 'different sources for the same skill' unless packages[name][:dir] == dir
      return
    end
    fields, body = read_skill(dir, exporting: true)
    extras = fields.slice(*EXTENSIONS)
    deps = extras.fetch('dependencies', [])
    raise Invalid, "#{name}: invalid dependencies" unless deps.is_a?(Array) && deps.all? { |d| valid_name?(d) }
    deps.each { |dep| collect(path((dir.parent + dep).to_s), packages, chain + [name]) }
    if deps.any?
      body = "Load #{deps.join(', ')} as prerequisites for this task only. " \
             "If a required skill is unavailable, stop and report the missing prerequisite.\n\n" + body
    end
    # Quoting every string avoids implicit typing differences between loaders.
    header = fields.slice(*STANDARD).map { |k, v| "#{k}: #{JSON.generate(v)}" }.join("\n")
    packages[name] = { dir: dir, extras: extras, skill: "---\n#{header}\n---\n#{body}", files: resources(dir) }
  end

  def export(out, sources)
    packages = {}
    sources.each { |dir| collect(dir, packages) }
    parents = out.parent.realpath.ascend.to_a
    if parents.any? { |p| p.basename.to_s == '_skills' || (p + 'SKILL.md').exist? }
      raise Invalid, 'choose an output outside skill trees'
    end
    # Worktrees can use a .git file. A file-copy kit can also lack Git.
    sources.each do |source|
      source.realpath.ascend do |dir|
        next unless (dir + '.git').exist? || (dir + '.skills/_skills').directory?
        if parents.any? { |p| File.identical?(dir, p) }
          raise Invalid, 'choose an output outside the source repository'
        end
      end
    end
    # Reserve an entirely new directory. Never clean up a pre-existing path.
    out.mkdir(0700)
    begin
      packages.each do |name, pkg|
        target = out + name
        target.mkdir
        (target + 'SKILL.md').binwrite(pkg[:skill])
        read_skill(target)
        pkg[:files].each do |rel|
          dest = target + rel
          dest.parent.mkpath
          source = pkg[:dir] + rel
          dest.open('wbx', source.executable? ? 0755 : 0644) { |f| IO.copy_stream(source.to_s, f) }
        end
      end
      manifest = packages.transform_values { |pkg| pkg[:extras] }
      (out + 'harness-manifest.json').write(JSON.pretty_generate(manifest) + "\n")
    rescue StandardError
      FileUtils.remove_entry_secure(out.to_s)
      raise
    end
    puts "Exported #{packages.size} skills. Review the manifest, conditional handoffs and host requirements."
  end
end

if $PROGRAM_NAME == __FILE__
  begin
    mode = ARGV.shift
    if %w[-h --help].include?(mode)
      puts Portable::USAGE
    elsif mode == 'validate' && ARGV.any?
      ARGV.each { |arg| Portable.read_skill(Portable.path(arg)) }
      puts "Validated #{ARGV.length} strict skill headers."
    elsif mode == 'export' && ARGV.length >= 2
      out = Portable.path(ARGV.shift)
      Portable.export(out, ARGV.map { |arg| Portable.path(arg) })
    else
      abort Portable::USAGE
    end
  rescue Portable::Invalid => e
    abort "ERROR: #{e.message}"
  rescue SystemCallError, EncodingError, JSON::GeneratorError => e
    abort "ERROR: #{e.class}. Check inputs and select a fresh destination under an existing directory."
  end
end
