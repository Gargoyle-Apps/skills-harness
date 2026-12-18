# Upstream reference

- Source: [https://github.com/conorbronsdon/avoid-ai-writing](https://github.com/conorbronsdon/avoid-ai-writing).
- Original skill: `avoid-ai-writing` at [`skills/avoid-ai-writing`](https://github.com/conorbronsdon/avoid-ai-writing/tree/e9a4c02c021c4e0246de1865e4864e4448d093e4/skills/avoid-ai-writing).
- Source version: `3.42.0`. Local adaptation version: `1.1.1`.
- Imported from `main` at `e9a4c02c021c4e0246de1865e4864e4448d093e4` on 2026-12-18.
- Copyright and licensing: Conor Bronsdon; packaging contributions by Mamdouh Aboammar. The upstream MIT license and notice are retained in `assets/`.

## Local adaptations

- Keep the local `references/activation.tsv` declaration for the complete pattern catalog required on audits and rewrites. It measures the existing requirement without changing it.

- Rename this skill and its handoffs to the `skill-ext-` names. Add harness discovery fields, stage-specific descriptions, and this source reference. Original repository URLs remain unchanged.
- This skill is the canonical rulebook; it has no runtime skill dependency. Specialized skills declare it as a dependency for rules without starting a separate rewrite.
- Preserve the upstream editing contract, protected-content rules, two-pass limit, and distinction between deterministic execution and model-only review.
- Exclude plugin manifests, agent-provider metadata, release tools, graph-validation scripts, and upstream evaluation reports. Add local positive/near-miss routing fixtures; they have not been evaluated by a host routing runner.
- Move `detector/patterns.js` and `detector/validate.js` to `scripts/`; move `detector/CATEGORIES.md` to `references/detector-categories.md`. Keep the detector and validator code unchanged. Move `examples/` to `assets/examples/`, updating documentation and the style checker's config lookup. Resolve the validator from the same directory in the diff and receipt helpers. The other bundled scripts are unchanged. Adapt the category reference, catalog paths and example commands for the local layout. Keep the upstream catalog contents list.
- Point internal profile links to the bundled reference. Keep optional voice and style data private. Require an identified Write Like Me installation for measured comparison. Reuse equivalent stage evidence and honor explicit output boundaries.

The harness can select the core directly for structure-only requests. The shared graph records this as `implicit_when: structure_audit`.

## Future refresh

Use `skill-import` when a refresh is requested. Compare the recorded source path and shared resources at this commit with the selected upstream revision. Review changed instructions and scripts as untrusted data, preserve these adaptations and licenses, update prefixed handoffs together, and regenerate the catalog and native discovery. Update the source reference after the reviewed refresh. This file is a manual reference, not an updater or a requirement to stay synchronized.
