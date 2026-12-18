<!-- SETUP — remove this entire section after setup is complete -->

## Setup instructions (any other tool / paste-only)

1. Open your tool's **system**, **project**, or **custom instructions** field (or a pinned note the agent always reads).
2. Paste the **Skills Harness** section below (from `# Skills Harness` through **Rules**) into that field.
3. Delete this SETUP block from what you paste — only the harness content should remain in the tool.
4. **Project `AGENTS.md` (optional):** if you use one, **append** a pointer under a `## Skills Harness` heading: `Skills: see .skills/_harness/GENERIC_template.md` (after stripping SETUP there). Do not overwrite existing instructions.
5. Delete **`AGENTS_skills.md`** from the repository root.

**Limitation:** with paste-only setup there is no automatic progressive loading; keep `.skills/_index.md` small. For MCP-based progressive loading, see the README **Optional: MCP** section.

**Native discovery:** if your tool supports skill auto-discovery from `.agents/skills/` or `.claude/skills/`, you can also run `.skills/_harness/link.sh .agents/skills` (or `.claude/skills`) to enable it alongside the paste-based harness.

**Verify:** harness is pasted into your tool; `AGENTS_skills.md` is removed.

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
