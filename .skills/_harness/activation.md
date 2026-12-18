# Estimating skill context

Run `.skills/_harness/check.sh --context` for a read-only report. It ignores `SKILLS_AUTO_LINK`. Only an explicit `--link` requests repairs during reporting. Add `--quiet` to suppress routine success messages. Warnings go to stderr. Estimates describe the installed harness catalog. Actual exposure and token usage depend on the host, model and session.

## Discovery

Some hosts list names and paths. Others show descriptions too, or omit individual descriptions under pressure. The report estimates both cases in characters using `.agents/skills/<name>/SKILL.md` and one separator per field. `SKILLS_NATIVE_METADATA_LIMIT` (default 8,000) flags the larger estimate for review. The separate fallback estimate measures the full root index in bytes. Actual lookups may read only a few rows or follow links to child indexes.

## Activation

The base estimate sums each reachable `SKILL.md` once, starting at the selected skill and following unconditional dependencies. It adds references declared for every call. The report also shows each conditional scenario separately. A warning appears if the base or any scenario exceeds `SKILLS_TRANSITIVE_WARN_BYTES` (default 20,000).

To account for required full-file reads, add an optional `references/activation.tsv` inside the skill that owns the files. Each row uses one literal tab between a scope and a skill-relative path.

```tsv
always	references/constraints.md
audit-or-rewrite	references/patterns.md
```

- Use `always` only for reads required on every invocation, including dependency use. Other scopes describe a condition in the skill's instructions. Start a scope with a lowercase letter and use lowercase letters, digits and hyphens.
- Equal scope names across dependencies describe the same scenario. Different names are independent alternatives. Each scenario includes the base, then adds files with that scope. Duplicate declarations of the same skill and path count once. Only use an estimate when that condition actually applies.
- Start paths with `references/`. Use letters, digits, underscores, dots and hyphens in path segments, starting with a letter, digit or underscore. Use regular files. Links inside a skill, missing paths and references to the manifest itself fail validation. The skill directory may be a managed symlink. Blank lines and comment lines starting with `#` are ignored.
- This manifest is for measurement only. Keep the actual read conditions in `SKILL.md`. Omit partial reads, optional material and files executed without reading their contents. The estimate excludes undeclared reads, later handoffs, user data and tool output.

For example, the writing rulebook requires its entire pattern catalog during an audit or rewrite. The following command shows the estimate for a direct rewrite.

```bash
.skills/_harness/check.sh --context | grep 'Activation estimate: skill-ext-voice-preserving-rewriter:'
```

With the v1.1.0 rewriter and v1.1.1 core, the two skill files total 51,913 bytes. The `audit-or-rewrite` scenario adds 173,811 bytes for a total of 225,724. A standalone comparison or flag interpretation does not incur that read merely by depending on the core.
