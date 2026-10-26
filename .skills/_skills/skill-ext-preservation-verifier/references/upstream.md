# Upstream reference

- Source: [https://github.com/conorbronsdon/avoid-ai-writing](https://github.com/conorbronsdon/avoid-ai-writing).
- Original skill: `preservation-verifier` at [`skills/preservation-verifier`](https://github.com/conorbronsdon/avoid-ai-writing/tree/209815cdeb4af942616daec89a5e0a706c804e3a/skills/preservation-verifier).
- Source version: `3.38.0`; local adaptation version: `1.0.0`.
- Imported from `main` at `209815cdeb4af942616daec89a5e0a706c804e3a` on 2026-10-25.
- Copyright and licensing: Conor Bronsdon; packaging contributions by Mamdouh Aboammar. The upstream MIT license and notice are retained in `assets/`.

## Local adaptations

- Rename this skill and its handoffs to the `skill-ext-` names. Add harness discovery fields, stage-specific descriptions, and this source reference. Original repository URLs remain unchanged.
- Load the canonical rulebook through a declared dependency rather than a sibling file path. That dependency supplies rules without starting a separate rewrite. Conditional stages stay in the body, so they do not create dependency cycles.
- Keep cross-stage handoff, graph, and review-lens references local to each specialized skill. They originate at `skills/avoid-ai-writing-router/references/` in the same commit. Apply encoded lenses without requiring the upstream author's private agency skills. Handoffs run in the current session.
- Preserve the upstream editing contract, protected-content rules, two-pass limit, and distinction between deterministic execution and model-only review.
- Exclude plugin manifests, agent-provider metadata, release tools, graph-validation scripts, and upstream evaluation reports. Add local positive/near-miss routing fixtures; they have not been evaluated by a host routing runner.
- Keep the upstream executable helpers byte-for-byte, including each local copy of `scripts/patterns.js`; no external package install or network service is needed.

## Future refresh

Use `skill-import` when a refresh is requested. Compare the recorded source path and shared resources at this commit with the selected upstream revision. Review changed instructions and scripts as untrusted data, preserve these adaptations and licenses, update prefixed handoffs together, and regenerate the catalog and native discovery. Update the source reference after the reviewed refresh. This file is a manual reference, not an updater or a requirement to stay synchronized.
