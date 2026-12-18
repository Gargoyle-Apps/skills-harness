# Contributing to skills-harness

The kit uses files for discovery and Bash for core maintenance. Optional tools support evaluation and strict packaging. Keep them independent of setup and the core checks.

## Changing the Rules block

The canonical Rules text lives in **`.skills/_harness/_rules.md`**. All templates reference this same set of rules, but each template embeds its own copy (so templates remain self-contained for copy-paste workflows).

When you change `_rules.md`:

1. Edit `.skills/_harness/_rules.md` with the new wording (canonical heading is `# Rules`; templates use `## Rules` plus the same bullet list).
2. Run `.skills/_harness/sync.sh --write` to propagate the updated rules into every `*_template.md`.
3. Run `.skills/_harness/check.sh` to verify all templates match the canonical source (works with macOS `/bin/bash` 3.2 and newer).

## Adding a new environment template

When a new tool gains a standard project-local config file:

1. Create `.skills/_harness/TOOLNAME_template.md` with the standard SETUP + harness body structure. Use an existing template as reference.
2. Copy the Rules block from `.skills/_harness/_rules.md` into the new template's `## Rules` section.
3. Add a row to the bootstrap table in `AGENTS_skills.md`.
4. Add a row to the **Supported tools** table in `README.md`.
5. If the tool uses special markup (like Cursor's YAML frontmatter), isolate it in that template — do not fork the Rules text.
6. Run `.skills/_harness/check.sh` to validate.

## Adding or editing a skill

Follow the bundled **skill-author** skill (`.skills/_skills/skill-author/SKILL.md`). In short:

> **Locally authored kit skills are unprefixed.** Use bare names like `skill-author` and `harness-upgrade` here. Locally authored consumer skills use repo initials (e.g. `uxpm-`, `gm-`). External imports use the reserved `skill-ext-<source-name>` prefix in both places, with an `upstream:` source reference; use **skill-import** for the import and review workflow.

1. Create `.skills/_skills/<name>/SKILL.md` using `skill-template` as a starting point.
2. Fill in YAML frontmatter (`name`, `description`, `triggers`, `dependencies`, `version`).
3. Run `.skills/_harness/build-index.sh --write` to regenerate `.skills/_index.md` from frontmatter.
4. Run `.skills/_harness/check.sh --link` to refresh every native target declared in `.skills/_meta.yml`.
5. Run `.skills/_harness/check.sh` to verify index-to-directory consistency.

Kit-authored skills ship unprefixed (`skill-author`, `skill-reviewer`, `harness-subtree`, …); bundled external imports retain `skill-ext-`. See [`.skills/_index.md`](.skills/_index.md) for the full list.

Generate catalog rows only from installed skill frontmatter. The default is one table; optional split layouts and their ownership/migration rules are documented in [index-layout.md](.skills/_harness/index-layout.md). Use `build-index.sh --dry-run` before a layout change and `--write` after approval. Do not hand-edit generated rows or links. Reconciliation invokes the same generator; preserve human-authored routing prose outside generated blocks.

New or changed skills with bundled scripts should pass **skill-reviewer** before merge. New external imports record at least their source repository and path in `upstream:`; include a resolved commit and date when available. Keep licenses and document adaptations in `references/upstream.md`. These references support manual refreshes and do not enforce synchronization — see **skill-import**.

## Testing

Use the validation script, zero-dependency smoke suite, and targeted manual testing:

- **`check.sh`** — run `.skills/_harness/check.sh` from the repo root. It checks:
  - Every index row has a matching skill directory (and vice versa)
  - Every `SKILL.md` has required frontmatter fields
  - Frontmatter `name` matches directory name
  - Rules blocks in all templates match `_rules.md`
  - When `.skills-harness/` exists or `consumer_skills_dir:` is declared, `_skills/<name>/` directory symlinks point at the expected kit or consumer targets (and `check.sh` prints `directory symlink → <target> ✓` on success — do not use `readlink` on inner `SKILL.md` paths; see **harness-subtree**)
  - Every path declared under `_meta.yml` `native_targets:` exists and mirrors `_skills/`; undeclared legacy installs are distinguished from configured-but-broken ones
  - Dependency targets and cycles, listing estimates with and without descriptions, index growth, skill size and [declared reference costs](.skills/_harness/activation.md)
  - Use **`check.sh --link`** or **`SKILLS_AUTO_LINK=1`** to create/sync all declared native targets before validating

- Run the **smoke suite** with `PATH=/usr/bin:/bin:/usr/sbin:/sbin /bin/bash .skills/_harness/tests/smoke.sh` to keep nested shell invocations on macOS Bash 3.2. It covers declared-target creation, missing-target failure, the undeclared empty-target path, dependency diagnostics, subtree migration sync, clean Cursor single-surface setup, and conflict scanning in Codex's current and legacy user-skill paths. It also runs standalone `tests/indexes.sh`, `tests/optional-frontmatter.sh`, `tests/migration-review.sh`, and `tests/pipeline-review.sh` for catalog generation/reconciliation, optional field contracts, upstream removal, backup exclusion, and quiet diagnostics.

- The smoke suite also checks conditional reference costs. For changes to optional tools, run their disposable tests separately.

  ```bash
  python3 .skills/_harness/tests/evaluation.py
  ruby .skills/_harness/tests/portable.rb
  ```

  The [evaluation guide](.skills/_harness/evaluation.md) covers blind routing prompts, graded tasks and matched provider runs. Keep observed results separate from synthetic scoring tests. For [portable packages](.skills/_harness/portable.md), verify source files stay unchanged and inspect companion instructions before distribution.

- **Manual smoke test** (before a release):
  1. Create a fresh temp directory; copy `AGENTS_skills.md` and `.skills/` into it.
  2. For at least one AGENTS-based and one sidecar template: follow SETUP; confirm destination file has no SETUP block and contains the harness.
  3. Verify that the installed names match across hosts. Record host version and which descriptions are visible. Test one clear match and one near miss with descriptions visible, then with names and paths only where supported.
  4. Check that a missing or ambiguous candidate leads to a targeted search. Repeat with discovery unavailable. Include a task needing no skill. Record unavailable conditions instead of claiming coverage.
  5. Verify the agent can follow `skill-author` to add a trivial skill.

## Versioning

- **Kit release (semver for the whole kit)** — follow the bundled **kit-release** skill (`.skills/_skills/kit-release/SKILL.md`). In one change set, update:
  - **`CHANGELOG.md`** — new `## [x.y.z] - date` section at the top of the release list
  - **`.skills/_meta.yml`** — `kit_version`
  - **`README.md`** — **Kit version** → **Current release:** `` `x.y.z` ``
  - **`AGENTS_skills.md`** — **Kit version:** `` `x.y.z` `` on the line under the main heading
  - Then run **`.skills/_harness/check.sh`** — it asserts those values match each other and the newest changelog heading.
- **Per-skill version** in each `SKILL.md` frontmatter — bump when that skill’s behaviour changes; mention significant skill bumps in the kit changelog when you cut a release.
- **`CHANGELOG.md`** — [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) for every kit release.

## Style guidelines

- Templates use **append with `## Skills Harness` heading** as the standard merge strategy.
- SETUP blocks are ephemeral; harness content is permanent. Keep them clearly separated with `<!-- SETUP -->` / `<!-- END SETUP -->` comments.
- Skills use task-specific kebab-case directory names, self-contained descriptions and natural trigger phrases. Give flexible tasks decision criteria and fragile tasks explicit sequences. Document completion evidence, stop conditions and any approvals.

## Frontmatter compatibility

All `SKILL.md` files must include `name` and `description` in YAML frontmatter per the [agentskills.io specification](https://agentskills.io/specification). These fields enable native IDE discovery across Cursor, Windsurf, Cline, Codex, Copilot, Claude Code, Gemini CLI, Roo Code, and OpenCode.

The harness requires `triggers`, `dependencies` and `version` in source files. Native discovery varies by host. Strict validators can reject these keys and `upstream`. Keep them in the source and generate a separate [strict export](.skills/_harness/portable.md) when needed.

| Field | Required by | Purpose |
|-------|-------------|---------|
| `name` | agentskills.io + harness | Must match directory name (kebab-case, 1–64 chars) |
| `description` | agentskills.io + harness | 1–1024 chars; used for native IDE matching and the index |
| `triggers` | harness only | User phrases for targeted catalog lookup |
| `dependencies` | harness only | Other skills to load first |
| `version` | harness only | Semver for humans |
| `compatibility` | optional Agent Skills field | Environment requirements, 1–500 characters when present |
| `metadata` | optional Agent Skills field | Flat string-to-string annotations, including advisory `family` |

Descriptions must carry their own selection criteria, including relevant near-miss exclusions. Harness `triggers`, prefixes, and index notes cannot supply essential scope omitted from descriptions. Prefixes describe ownership/deployment. Optional fields are preserved in frontmatter; `_meta.yml` controls index grouping, and `metadata.family` does not override it. See **skill-template** for the validator's single-line scalar and flat block/flow map syntax.

## Environment overrides

Both `check.sh`, `link.sh`, and `skill-conflicts.sh` derive paths from their own location. If your repo has a non-standard layout (monorepo, submodule, `tools/.skills/`), override with environment variables:

| Variable | Used by | Default |
|----------|---------|---------|
| `SKILLS_HARNESS_DIR` | check, link, skill-conflicts | directory containing the script |
| `SKILLS_DIR` | check, link, skill-conflicts | `../_skills` relative to harness |
| `SKILLS_REPO_ROOT` | check, link | two levels above harness |
| `SKILLS_INDEX` | check | `../_index.md` relative to harness |
| `SKILLS_RULES` | check | `_rules.md` in harness dir |
| `SKILLS_META` | check, link | `../_meta.yml` relative to harness |
| `SKILLS_CHECK_KIT_SURFACES` | check | auto: `0` if `.skills-harness/` exists at repo root or `_meta.yml` has `role: consumer`; otherwise `1`. Set explicitly to override. |
| `SKILLS_AUTO_LINK` | check | `0` (default). Set to `1` to sync declared native targets before validating. A `--context` report requires explicit `--link` for repairs. |
| `SKILLS_NATIVE_METADATA_LIMIT` | check | `8000` characters for the larger listing estimate |
| `SKILLS_TRANSITIVE_WARN_BYTES` | check | `20000` bytes for the base or a declared scenario |
| `SKILLS_INDEX_WARN_BYTES` | check | `12000` bytes |
| `SKILLS_SKILL_LARGE_LINES` / `SKILLS_SKILL_SPLIT_LINES` | check | `180` / `350` lines |

`check.sh` also accepts `--quiet` (suppress routine success output), `--context` (show estimates even below thresholds) and `--link` (sync every declared native target).

## Symlink helper (`link.sh`)

`.skills/_harness/link.sh <target-dir>` creates symlinks from `<target-dir>/<skill-name>` to `.skills/_skills/<skill-name>` for every skill directory and records `<target-dir>` under `_meta.yml` `native_targets:`. It is idempotent. Pass `--clean` to remove existing symlinks before creating new ones, or `--no-record` for a temporary target.

When adding a new IDE template, include a "Native discovery" SETUP step calling `link.sh` with the IDE's cross-agent path (`.agents/skills/` or `.claude/skills/`).
