# Strict Agent Skills packages

Use `portable.rb` to prepare local copies for hosts that reject extra frontmatter fields. The **skill-export** skill covers both local packaging and publishing to another harness repository. The packaging tool runs offline with Ruby 2.6+ and its standard library. It leaves source skills, discovery links and indexes alone.

## Example

From the kit root, choose a fresh output directory outside the source repository. For a single skill and its required companions, run

```bash
stage=$(mktemp -d)
ruby .skills/_harness/portable.rb export "$stage/portable-set" .skills/_skills/skill-reviewer
ruby .skills/_harness/portable.rb validate "$stage/portable-set"/*/
```

The example produces `skill-reviewer/`, `skill-template/` and `harness-manifest.json`. Supply more input directories to include conditional companions. To stage this kit's entire catalog in a clean checkout, use `.skills/_skills/*/` as the input list. Review the selection first if your directory contains local backups or other skills. Run `ruby .skills/_harness/tests/portable.rb` for the disposable fixture tests (Minitest).

## What changes

- **Validate** checks each named directory's `SKILL.md` and stops on the first error. Its strict profile follows the [Agent Skills fields](https://agentskills.io/specification) and [Claude packaging rules](https://code.claude.com/docs/en/skills#using-skill-frontmatter-outside-claude-code). Require a matching lowercase ASCII name, nonempty description without angle brackets and a Markdown body. Optional fields are `license`, `compatibility`, `allowed-tools` and string-to-string `metadata`. Quote numeric, date-like and boolean-like strings. YAML tags, anchors, duplicates and merges fail validation. Unmodified harness headers intentionally fail this check.
- **Export** accepts those six fields plus the kit's `version`, `triggers`, `dependencies` and `upstream`. It records the latter fields in the sibling manifest, rewrites the header, preserves the original body and validates each staged header. Unknown fields stop the export. Keep the manifest for provenance and dependency review outside the individual packages.
- The exporter stages required sibling skills recursively, once each, and prepends their names to the caller's instructions. Missing, cyclic or ambiguous dependencies fail. Install the required companions together on a host that can load them. Conditional handoffs and project prerequisites such as harness scripts remain in the body. Check those paths on the destination. A passing header alone cannot establish host discovery, tool permissions or workflow behavior.

## File boundaries

Check destination-specific constraints separately, including reserved names, upload size and available tools. This validator checks a shared field profile and cannot certify acceptance by every provider.

Use trusted, reviewed input directories. For subtree installs, pass the real vendored directories and ensure required siblings are present there. The tool rejects traversal, symlinks, hard-linked files, special files, hidden entries and common credential or backup filenames. The source layout must contain only `SKILL.md` and optional `assets/`, `references/` and `scripts/` trees. It copies these trees including licenses, notices and any advisory `references/activation.tsv`. Review their contents for private data and unintended resources before distribution. Filename checks cannot inspect arbitrary file contents.

The destination must be new and outside skill trees and source repositories. The tool recognizes source roots by `.git` or `.skills/_skills`. No packaging step executes bundled scripts, uploads files, creates a PR or modifies host settings.
