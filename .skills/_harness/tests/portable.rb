#!/usr/bin/env ruby
# Run separately from the Bash smoke suite. All writes use disposable fixtures.
require 'minitest/autorun'
require 'open3'
require 'tmpdir'
require_relative '../portable'

class PortableTest < Minitest::Test
  def setup
    @tmp = Pathname(Dir.mktmpdir('portable-test')).realpath
    @out = @tmp + 'output'
  end

  def teardown
    FileUtils.remove_entry_secure(@tmp.to_s)
  end

  def skill(name, extra = '')
    dir = @tmp + name
    dir.mkpath
    (dir + 'SKILL.md').write("---\nname: #{name}\ndescription: A test\n#{extra}\n---\n# Body\n")
    dir
  end

  def invoke(*args)
    output, status = Open3.capture2e(RbConfig.ruby, File.expand_path('../portable.rb', __dir__), *args.map(&:to_s))
    assert status.success?, output
  end

  def rejects_export(dir)
    assert_raises(Portable::Invalid, SystemCallError) { Portable.export(@out, [dir]) }
    refute @out.exist?
  end

  def test_strict_profile
    dir = skill('test', <<~YAML)
      license: MIT
      allowed-tools: Bash(jq:*)
      compatibility: Needs jq
      metadata: {revision: "1", author: team}
    YAML
    invoke('validate', dir)
    invoke('export', @out, dir)
    assert_equal Portable.read_skill(dir), Portable.read_skill(@out + 'test')
    ['metadata: {revision: 1}', 'metadata: []', 'metadata: {a: b, a: c}', 'metadata: {a: {b: c}}',
     'license: []', 'compatibility: true', 'compatibility: ' + 'x' * 501, 'allowed-tools: [sh]',
     'name: test', 'version: "1"', 'custom: true', 'metadata: &x {a: b}', 'metadata: !unknown {}'].each do |bad|
      assert_raises(Portable::Invalid, bad) { Portable.read_skill(skill('test', bad)) }
    end
    ['name: other', 'description: 12', 'description: " "', 'description: <xml>', 'description: ' + 'x' * 1025].each do |bad|
      doc = skill('test') + 'SKILL.md'
      doc.write(doc.read.sub(/^#{bad.split(':').first}:.*$/, bad))
      assert_raises(Portable::Invalid, bad) { Portable.read_skill(dir) }
    end
    assert_raises(Portable::Invalid) { Portable.read_skill(skill('bad--name')) }
    @out = @tmp + 'unknown'
    rejects_export(skill('test', 'unknown: value'))
  end

  def test_transitive_dependencies_provenance_and_resources
    root = skill('start', "dependencies: [middle, last]\nversion: '1.2.3'\ntriggers: [hello]\nupstream: {imported: 2026-12-18}")
    skill('middle', "dependencies:\n  - last")
    skill('last')
    (root + 'scripts').mkdir
    (root + 'references').mkdir
    (root + 'scripts/run.sh').write("exit 12\n")
    (root + 'scripts/run.sh').chmod(0755)
    (root + 'references/activation.tsv').write("advisory\n")
    original = (root + 'SKILL.md').read
    invoke('export', @out, root)
    manifest = JSON.parse((@out + 'harness-manifest.json').read)
    assert_equal %w[last middle start], manifest.keys.sort
    assert_equal %w[middle last], manifest['start']['dependencies']
    assert_equal '2026-12-18', manifest['start']['upstream']['imported']
    assert_equal '1.2.3', manifest['start']['version']
    assert_equal ['hello'], manifest['start']['triggers']
    assert_equal original, (root + 'SKILL.md').read
    assert_equal "advisory\n", (@out + 'start/references/activation.tsv').read
    assert (@out + 'start/scripts/run.sh').executable?
    assert_equal "exit 12\n", (@out + 'start/scripts/run.sh').read
    fields, body = Portable.read_skill(@out + 'start')
    assert_equal %w[name description], fields.keys
    assert_includes body, 'middle, last'
    assert body.end_with?("# Body\n")
  end

  def test_invalid_dependencies
    ['[../outside]', '[missing]', '[start]', 'other', '[false]'].each do |deps|
      rejects_export(skill('start', "dependencies: #{deps}"))
    end
    skill('other', 'dependencies: [start]')
    rejects_export(skill('start', 'dependencies: [other]'))
  end

  def test_paths_and_existing_destinations
    root = skill('test')
    (@tmp + 'alias').make_symlink(root)
    assert_raises(Portable::Invalid) { Portable.path((@tmp + 'alias/target').to_s) }
    assert_raises(Portable::Invalid) { Portable.path('parent/../other') }
    assert_raises(Portable::Invalid) { Portable.export(root + 'nested', [root]) }
    @out.mkdir
    (@out + 'marker').write('keep')
    assert_raises(Errno::EEXIST) { Portable.export(@out, [root]) }
    assert_equal 'keep', (@out + 'marker').read
  end

  def test_source_checkout_is_read_only
    root = skill('test')
    (@tmp + '.git').write('gitdir: fixture')
    rejects_export(root)
    (@tmp + '.git').unlink
    (@tmp + '.skills/_skills').mkpath
    (@tmp + '.agents/skills').mkpath
    @out = @tmp + '.agents/skills/output'
    rejects_export(root)
  end

  def test_unsafe_resources
    root = skill('test')
    assets = root + 'assets'
    assets.mkdir
    %w[.env credentials.json secret.key private.pem notes.bak].each do |bad|
      (assets + bad).write('fixture')
      rejects_export(root)
      (assets + bad).unlink
    end
    (assets + 'alias').make_symlink(@tmp)
    rejects_export(root)
  end
end
