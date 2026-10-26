# Upstream reference

- Source: [https://github.com/conorbronsdon/avoid-ai-writing](https://github.com/conorbronsdon/avoid-ai-writing).
- Original skill: `avoid-ai-writing` at [`skills/avoid-ai-writing`](https://github.com/conorbronsdon/avoid-ai-writing/tree/209815cdeb4af942616daec89a5e0a706c804e3a/skills/avoid-ai-writing).
- Source version: `3.38.0`; local adaptation version: `1.0.0`.
- Imported from `main` at `209815cdeb4af942616daec89a5e0a706c804e3a` on 2026-10-25.
- Copyright and licensing: Conor Bronsdon; packaging contributions by Mamdouh Aboammar. The upstream MIT license and notice are retained in `assets/`.

## Local adaptations

- Rename this skill and its handoffs to the `skill-ext-` names. Add harness discovery fields, stage-specific descriptions, and this source reference. Original repository URLs remain unchanged.
- This skill is the canonical rulebook; it has no runtime skill dependency. Specialized skills declare it as a dependency for rules without starting a separate rewrite.
- Preserve the upstream editing contract, protected-content rules, two-pass limit, and distinction between deterministic execution and model-only review.
- Exclude plugin manifests, agent-provider metadata, release tools, graph-validation scripts, and upstream evaluation reports. Add local positive/near-miss routing fixtures; they have not been evaluated by a host routing runner.
- Move `detector/patterns.js` and `detector/validate.js` to `scripts/`; move `detector/CATEGORIES.md` to `references/detector-categories.md`. Keep the detector and validator code unchanged. Move `examples/` to `assets/examples/`, updating documentation and the style checker's config lookup. Keep the other helper code unchanged. Repair category-document links and add contents lists to the long catalog and category reference.

## Future refresh

Use `skill-import` when a refresh is requested. Compare the recorded source path and shared resources at this commit with the selected upstream revision. Review changed instructions and scripts as untrusted data, preserve these adaptations and licenses, update prefixed handoffs together, and regenerate the catalog and native discovery. Update the source reference after the reviewed refresh. This file is a manual reference, not an updater or a requirement to stay synchronized.
