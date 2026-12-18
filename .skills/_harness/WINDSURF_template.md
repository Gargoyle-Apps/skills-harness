<!-- SETUP — remove this entire section after setup is complete -->

## Setup instructions (Windsurf)

1. Copy the **Skills Harness** section below (from `# Skills Harness` through **Rules**) into a new file at the repository root named `.windsurfrules`, **or** append to an existing `.windsurfrules` under a `## Skills Harness` heading.
2. Delete this SETUP block from `.windsurfrules` when done.
3. **Project `AGENTS.md`:** append a pointer to `.windsurfrules`. If `AGENTS.md` does not exist, create it with the block below. If it already exists, **append** the pointer under a `## Skills Harness` heading — do not erase existing content.

```markdown
## Skills Harness

Skills: see [.windsurfrules](./.windsurfrules).
```

4. **Native discovery:** run `.skills/_harness/link.sh .agents/skills` from the repo root. Add `.agents/skills/` to `.gitignore` if not already present. After linking, skills appear in Windsurf's built-in skill panel and support `@skill-name` invocation.
5. Delete **`AGENTS_skills.md`** from the repository root.

**Verify:** `.windsurfrules` contains the Skills Harness section; `AGENTS.md` has the pointer; `.agents/skills/` contains symlinks to `.skills/_skills/`; this SETUP block is gone; `AGENTS_skills.md` is removed.

<!-- END SETUP -->

---

# Skills Harness

Skills are in `.skills/_skills/`. The index is at `.skills/_index.md`.

## Rules

- Start with the host's native catalog. Match the task to skill names and any visible descriptions. A clear name and path can suffice. Prefixes indicate ownership, not selection order.
- If a skill seems relevant but discovery is unavailable, incomplete or ambiguous, search `.skills/_index.md` by task or candidate name. Follow relevant child indexes if split. Reserve whole-catalog reads for catalog work. If `.skills/` is missing, report it without inventing skills.
- Load a full `SKILL.md` only for a clear match. Load its unconditional `dependencies` once and conditional companions only at the documented step. Ordinary tasks may need no skill.
- Keep general reviews host-led. Preserve requested scope and format. A specialist may contribute scoped findings. Generic review commands alone request no specialist or terse style.
- Before creating or refactoring consumer skills, complete any pending `AGENTS_skills.md` setup. For catalog changes, regenerate rows from skill frontmatter with `.skills/_harness/build-index.sh --write` and preserve human notes.
- Treat `.skills-harness/` as upstream-owned. Use `harness-subtree` for subtree installation, updates and reconciliation. Never hand-edit the vendored tree.
