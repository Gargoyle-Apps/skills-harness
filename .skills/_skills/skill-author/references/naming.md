# Skill naming and prefixes

Read this reference only when deriving, choosing, or validating a new skill name.

## Test the name without a description

Compare the actual directory names and paths a host would show. After any required prefix, use task words that separate neighboring actions. For example, `ops-preview-restore` and `ops-restore-backup` distinguish a preview from a write better than `ops-recovery` and `ops-helper`. Check one request for each neighbor and one that needs neither. A name identifies a candidate. The skill still has to enforce its own scope and approvals.

If an existing name is ambiguous, test targeted lookup by user intent before proposing a rename. Record any misses and check references, dependencies and explicit invocations before a separately requested migration.

## Default rule

Locally authored kit skills in the upstream `skills-harness` repository are unprefixed. Skills authored in a consumer repository use `<repo-prefix>-<name>` so their ownership is visible and names do not collide across repositories. External imports use the reserved `skill-ext-<source-name>` convention in either repository, with an upstream reference; do not add a consumer prefix to them.

## External imports

Use **skill-import** to bring in external skills. The directory, frontmatter name, dependencies, and handoffs use the `skill-ext-` name. Record the source repository and skill path in `upstream:`; a ref, resolved commit, date, and linked adaptation note help future refreshes. This is a reference convention, not automatic synchronization. Keep an existing `skill-ext-` prefix once. If two sources would collide, add a short source-owner qualifier after `skill-ext-` and record the original name. Do not rename existing imports or locally authored skills just to adopt this convention.

## Consumer prefix derivation

Derive the default prefix from the consumer repository's root directory:

1. Split the directory name on hyphens, underscores, and whitespace; collapse consecutive separators.
2. Take the lowercase first letter of every non-empty segment.
3. Append `-`.

| Repository directory | Prefix |
|---|---|
| `ux-package-management` | `uxpm-` |
| `eng-package-management` | `epm-` |
| `git-minder` | `gm-` |
| `warehouse` | `w-` |
| `ware_house` | `wh-` |
| `Media Library` | `ml-` |
| `skills-harness` | none; upstream kit |

Use the prefixed form for the directory, frontmatter `name`, and generated index entry. Renaming an existing unprefixed consumer skill is out of scope unless the user asks.

## Declared prefixes

A consumer with multiple skill families, or an unsuitable derived prefix, may declare allowed prefixes in `.skills/_meta.yml`:

```yaml
kit_version: "1.0.0"
repo_url: "https://github.com/example/build-tools"
prefixes:
  - bld-
  - bin-
```

When `prefixes:` exists:

- Every consumer-authored skill starts with one listed prefix. External `skill-ext-` imports are exempt and need no entry here.
- Choose the prefix matching the skill family; ask the user only when context cannot decide safely.
- The list replaces the derived default. A single entry is the supported override for a single-family repo.
- Each entry ends in `-` and contains only lowercase alphanumerics and hyphens.
- Locally authored kit skills remain unprefixed; kit-bundled external imports retain `skill-ext-`.

When `prefixes:` is absent, use the derived default. Declare multiple prefixes only when one prefix cannot describe the repository's actual skill families. `.skills/_harness/migrate-to-subtree.sh` accepts the same declared list.
