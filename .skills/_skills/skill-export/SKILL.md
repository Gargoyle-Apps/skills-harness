---
name: skill-export
description: "Exports skills to another repository by PR or stages a local standards-only package for strict hosts. Use for outbound sharing or packaging, excluding imports and validation alone."
triggers:
  - export skill
  - publish skill
  - share skill to another repo
  - package a skill for upload
dependencies: []
version: "1.1.0"
---

# Skill Export

Choose the requested destination. A harness repository receives a copy with an `upstream:` block pointing back here for refresh via **skill-import**. A strict host needs a local package with standard frontmatter.

## Hard rule — target only

Keep the source repository read-only during export. Write only to the specified target repository or a new destination outside the source repository.

## When to use

- Share a consumer-authored prefixed skill with another team repo
- Re-publish an updated skill downstream (user names the target)
- Stage a local package for a host that rejects harness fields

**Not for:** importing (**skill-import**) or creating new skills (**skill-author**).

## Local package

Follow the export and validation steps in `.skills/_harness/portable.md`. Verify the staged files, license notices and required companions. Keep provenance in the separate manifest. Report outstanding host requirements and stop. A local packaging request does not authorize a branch, PR or upload.

## Repository export

The exported copy in the **target** repo:

```yaml
upstream:
  repo: <this-repo-owner/name>
  ref: main
  path: .skills/_skills/<skill-name>
  imported: 2026-07-21
  imported-commit: <sha at export time>
```

No reciprocal metadata is written on the source skill in this repo.

### Steps

1. **Pick skills and target** — which skill(s), target `owner/repo`, and destination path (usually `.skills/_skills/<name>/` or the target's documented skills root).

2. **Confirm with user** — restate target repo, branch name, and skill list; wait for explicit approval before creating a branch or PR.

3. **Assemble payload** — copy `SKILL.md`, `scripts/`, `references/`, `assets/`. Strip harness-only wiring (index rows, `.skills/_harness` references). Add `upstream:` on the target copy.

4. **Land via PR** — create a branch on the target and open a pull request. Never direct-push to the target's default branch without project policy allowing it.

5. **Stop** — export completes when the target PR is open (or the user asked for a local copy only). Do not modify this repo.

Optional trigger evals: `references/trigger-evals.json`.

### Re-publishing

Re-run export: newer payload from source paths, refresh target `upstream:` dates/commits, open a fresh PR on the target. Still no writes here.

## What not to do

- Don't modify this repo during or after export
- For repository exports, strip kit-specific wiring. For a local package, preserve the body and flag any required harness paths.
- Don't echo or commit credentials used to push to the target
