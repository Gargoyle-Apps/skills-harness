<!-- SETUP — remove this entire section after setup is complete -->

## Setup instructions (Cursor)

1. Delete this SETUP section (from the opening comment through `<!-- END SETUP -->` inclusive).
2. Install the harness into root **`AGENTS.md`**:
   - **If `AGENTS.md` does not exist:** create it containing only the harness below (from `# Skills Harness` through the Rules bullets — no YAML frontmatter).
   - **If `AGENTS.md` already exists** with project content: **append** the harness under a new `## Skills Harness` heading. Do not replace existing project instructions.
3. **Native discovery:** run `.skills/_harness/link.sh .agents/skills` from the repo root. This records the target in `.skills/_meta.yml`; add `.agents/skills/` to `.gitignore` if not already present.
4. Delete **`AGENTS_skills.md`** from the repository root (the temporary bootstrap file).

**Verify:** `AGENTS.md` contains the Skills Harness section exactly once; no duplicate always-on copy exists in `.cursor/rules/skills-harness.mdc`; `.agents/skills/` contains symlinks to `.skills/_skills/`; this SETUP block is gone; `AGENTS_skills.md` is removed.

<!-- END SETUP -->

---

# Skills Harness (Cursor)

Skills are in `.skills/_skills/`. The index is at `.skills/_index.md`.

## Rules

- Start with the host's native catalog. Match the task to skill names and any visible descriptions. A clear name and path can suffice. Prefixes indicate ownership, not selection order.
- If a skill seems relevant but discovery is unavailable, incomplete or ambiguous, search `.skills/_index.md` by task or candidate name. Follow relevant child indexes if split. Reserve whole-catalog reads for catalog work. If `.skills/` is missing, report it without inventing skills.
- Load a full `SKILL.md` only for a clear match. Load its unconditional `dependencies` once and conditional companions only at the documented step. Ordinary tasks may need no skill.
- Keep general reviews host-led. Preserve requested scope and format. A specialist may contribute scoped findings. Generic review commands alone request no specialist or terse style.
- Before creating or refactoring consumer skills, complete any pending `AGENTS_skills.md` setup. For catalog changes, regenerate rows from skill frontmatter with `.skills/_harness/build-index.sh --write` and preserve human notes.
- Treat `.skills-harness/` as upstream-owned. Use `harness-subtree` for subtree installation, updates and reconciliation. Never hand-edit the vendored tree.

<!-- END RULES -->
