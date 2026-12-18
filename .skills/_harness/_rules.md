# Rules

- Start with the host's native catalog. Match the task to skill names and any visible descriptions. A clear name and path can suffice. Prefixes indicate ownership, not selection order.
- If a skill seems relevant but discovery is unavailable, incomplete or ambiguous, search `.skills/_index.md` by task or candidate name. Follow relevant child indexes if split. Reserve whole-catalog reads for catalog work. If `.skills/` is missing, report it without inventing skills.
- Load a full `SKILL.md` only for a clear match. Load its unconditional `dependencies` once and conditional companions only at the documented step. Ordinary tasks may need no skill.
- Keep general reviews host-led. Preserve requested scope and format. A specialist may contribute scoped findings. Generic review commands alone request no specialist or terse style.
- Before creating or refactoring consumer skills, complete any pending `AGENTS_skills.md` setup. For catalog changes, regenerate rows from skill frontmatter with `.skills/_harness/build-index.sh --write` and preserve human notes.
- Treat `.skills-harness/` as upstream-owned. Use `harness-subtree` for subtree installation, updates and reconciliation. Never hand-edit the vendored tree.
