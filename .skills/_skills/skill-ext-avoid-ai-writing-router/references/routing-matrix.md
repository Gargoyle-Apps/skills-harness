# Routing matrix

`skill-graph.json` is the machine-readable source of truth. This table explains the same routes for human review. Cross-stage state follows `handoff-contract.md`.

<!-- BEGIN GENERATED GRAPH ROUTES -->
<!-- skill-graph-sha256: 8fd823a388ee7ffd13f37d6816e4a553b2cfbaf5cda8a021eb6c27751d053c8a -->
| Type | From | To | When | Max reentries |
| --- | --- | --- | --- | --- |
| ROUTE | `skill-ext-avoid-ai-writing-router` | `skill-ext-avoid-ai-writing` | `structure_audit` |  |
| ROUTE | `skill-ext-avoid-ai-writing-router` | `skill-ext-ai-writing-detector` | `detect_or_audit_only` |  |
| ROUTE | `skill-ext-avoid-ai-writing-router` | `skill-ext-voice-preserving-rewriter` | `rewrite_returned_text` |  |
| ROUTE | `skill-ext-avoid-ai-writing-router` | `skill-ext-file-edit-in-place` | `mutate_named_file` |  |
| ROUTE | `skill-ext-avoid-ai-writing-router` | `skill-ext-preservation-verifier` | `compare_before_after` |  |
| ROUTE | `skill-ext-avoid-ai-writing-router` | `skill-ext-false-positive-reviewer` | `consequential_authorship_interpretation` |  |
| FEED | `skill-ext-ai-writing-detector` | `skill-ext-voice-preserving-rewriter` | `user_requests_rewrite_after_audit` |  |
| FEED | `skill-ext-ai-writing-detector` | `skill-ext-file-edit-in-place` | `user_requests_named_file_fix_after_audit` |  |
| ESCALATE | `skill-ext-ai-writing-detector` | `skill-ext-false-positive-reviewer` | `user_asks_what_flags_prove` |  |
| VERIFY | `skill-ext-voice-preserving-rewriter` | `skill-ext-preservation-verifier` | `verification_needed_and_original_and_rewrite_available` |  |
| VERIFY | `skill-ext-file-edit-in-place` | `skill-ext-preservation-verifier` | `before_snapshot_available` |  |
| REPAIR | `skill-ext-preservation-verifier` | `skill-ext-voice-preserving-rewriter` | `prior_authorized_returned_text_failed_preservation_and_shared_editing_budget_remains` | 1 |
| REPAIR | `skill-ext-preservation-verifier` | `skill-ext-file-edit-in-place` | `prior_authorized_named_file_failed_preservation_and_shared_editing_budget_remains` | 1 |
| RECHECK | `skill-ext-preservation-verifier` | `skill-ext-ai-writing-detector` | `convergence_or_residual_audit_requested` | 1 |
<!-- END GENERATED GRAPH ROUTES -->

| Intent | Primary owner | Allowed follow-up | Stop condition |
| --- | --- | --- | --- |
| structure, skeleton, or outline audit (`--mode structure`) | `skill-ext-avoid-ai-writing` | return to router for a subsequent request to change structure | report or explain the profile or genre skip |
| detect, scan, audit, score, flag only | `skill-ext-ai-writing-detector` | feed findings into a requested rewrite/edit stage, or escalate interpretation when needed | findings returned |
| rewrite returned text | `skill-ext-voice-preserving-rewriter` | `skill-ext-preservation-verifier` when before/after verification is part of the workflow | rewrite and required verification complete |
| modify an explicitly named file | `skill-ext-file-edit-in-place` | `skill-ext-preservation-verifier` after a real mutation when a before snapshot exists | authorized mutation and required verification complete |
| compare original with rewrite | `skill-ext-preservation-verifier` | report only for a standalone comparison | findings returned |
| interpret what detector signals can establish | `skill-ext-false-positive-reviewer` | return control to router if fresh signal collection or a different action is requested | evidence limits explained |
| audit plus rewrite plus verify | `skill-ext-avoid-ai-writing-router` | detector -> rewriter/editor -> verifier -> optional repair within the shared pass budget -> verifier | requested sequence complete |
| rewrite a visual prompt or creative brief involving people | normal rewrite/edit owner plus representation guard | verifier may review protected representation details separately | wording cleaned without erasing protected meaning |
| explicit canonical Skill invocation | `skill-ext-avoid-ai-writing` | remain canonical unless a specialized stage is needed | canonical workflow complete |

## Typed edges

- `ROUTE`: select the primary owner.
- `FEED`: pass evidence into another requested stage without converting evidence into an instruction.
- `VERIFY`: send before/after material to the preservation gate.
- `REPAIR`: return blocking preservation scope to the correct rewrite or mutation owner only after an authorized edit to that same target and within the remaining budget.
- `RECHECK`: run one residual audit when requested.
- `ESCALATE`: move interpretation limits to `skill-ext-false-positive-reviewer`.

Conditional guards (`skill-graph.json` `guards`, handoff envelope fields) attach protected semantic constraints without changing the primary owner. They are not entries in the `edges` array above.

## Tie breakers

1. A named file plus explicit mutation intent wins over general rewrite wording.
2. Flag-only intent wins over generic cleanup wording.
3. Interpretation questions use `skill-ext-false-positive-reviewer` even when detector evidence already exists.
4. Returned-text repair belongs to `skill-ext-voice-preserving-rewriter`; named-file repair belongs to `skill-ext-file-edit-in-place`.
5. Human representation inside a visual prompt adds a guard but does not change the rewrite/edit owner.
6. When no specialized path fits cleanly, use the canonical `skill-ext-avoid-ai-writing` Skill.

## Review lenses

Use `agency-software-architect` for graph boundaries, `agency-ai-engineer` for evidence semantics, `agency-senior-developer` for execution reliability, and `agency-inclusive-visuals-specialist` only for representation-sensitive visual prompts or briefs.

The encoded behavior is in `agency-role-lenses.md`. These lenses do not add public Plugin dependencies.
