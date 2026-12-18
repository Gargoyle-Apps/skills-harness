# Compare skill discovery and task outcomes

Use this optional offline tool to evaluate a change on the hosts that will consume it. Python 3.8+ prepares prompts and scores observations. A maintainer runs the hosts separately. No API calls, installs, or model runs occur during preparation, scoring, or tests.

## Prepare a paired run

Start in a trusted upstream kit checkout. Keep the evaluator, fixture keys, and results **outside** the agent's workspace. Freeze this evaluator and its fixtures for the comparison.

To test a consumer subset, make a disposable copy of the evaluator's `.skills/` tree with only the desired skills. Adapt that copy's `task-evals.json` to include cases only for installed skills and a control with `skill` set to null. Keep each case's `prompt` and grading `criteria` separate. Use the same fixtures for all variants.

```sh
bench=$(mktemp -d)
python3 .skills/_harness/evaluate.py prepare "$bench/pilot" --sample 12
python3 .skills/_harness/evaluate.py prepare "$bench/baseline" --sample 0
```

Each new directory gets `prompts.jsonl` and a `run.json` template. Copy the latter for each run. Omit `--sample` for all routes. Sampling takes a stable prefix ordered by prompt hash. By default runs include all [task cases](task-evals.json). The task about enabling native discovery tests whether an ambiguous name leads to a targeted fallback. The arithmetic control needs no skill.

Use `--routes-only` to compare discovery conditions without executing tasks. Score those runs separately. Use a run with tasks to compare against the no-skill baseline. Only the evaluator reads the grading criteria.

The tool merges matching trigger queries across skills after trimming and case folding. It accepts strings and objects with a `query`. A near miss for one skill can be a positive case for another. Routing measures the first choice, so each prompt may have at most one positive label. Resolve conflicting fixtures before a comparison. Only `should_trigger` and `should_not_trigger` supply routing labels. Never give the model the answer key, reasons, grades, or earlier transcripts.

## Set up equal catalogs

Use disposable directories outside existing projects with isolated profiles. Disable personal skills, plugins, inherited instructions, access to real projects, and external actions. Permit only read-only inspection and any explicitly allowed local checks on synthetic data. Start each case in a fresh session. Repeat each condition with the same cases, model settings and tool permissions.

| Variant | Contents |
|---|---|
| `no-skill` | Empty directory. Run baseline tasks only and set `catalog` to `[]`. |
| `native` | The same skills exposed in the host's native directory, without index or harness instructions. |
| `harness` | Native directory, current fallback index and installed harness rules. |
| `candidate` | Same setup with the proposed change. Pin both revisions and describe the difference. |

For each skill-enabled run use a fresh fixture. This example copies the trusted kit's skills, excludes evaluation answers, and links only the selected host directory. Use the corresponding columns for the host being tested.

| Host | Launch in fixture | Native directory | Rules file |
|---|---|---|---|
| Codex CLI | `codex` | `.agents/skills` | `AGENTS.md` |
| Claude Code | `claude` | `.claude/skills` | `CLAUDE.md` |
| Gemini CLI | `gemini` | `.agents/skills` | `GEMINI.md` |

```sh
work=$(mktemp -d)
native=.agents/skills
rules=AGENTS.md
python3 -c '
from pathlib import Path
from shutil import copytree, ignore_patterns
import sys
for src in Path(".skills/_skills").iterdir():
    if (src / "SKILL.md").is_file() and not src.name.startswith((".", "_")) and not src.name.endswith(".bak"):
        copytree(src, Path(sys.argv[1]) / ".skills/_skills" / src.name,
                 ignore=ignore_patterns("*eval*.json"))
' "$work"
SKILLS_REPO_ROOT="$work" SKILLS_DIR="$work/.skills/_skills" .skills/_harness/link.sh --no-record "$native"
# For harness and candidate only, using that variant's checkout
cp .skills/_index.md "$work/.skills/"
if test -d .skills/_indexes; then cp -R .skills/_indexes "$work/.skills/"; fi
cp .skills/_harness/_rules.md "$work/$rules"
```

Verify the installed names against `run.json`'s `catalog` before starting. A host may expose fewer names than are installed. Record what it actually shows. For an unavailable-discovery test, skip the link step and retain the fallback catalog. For a partial test, hide the same entries in each run and record which ones. Use a host's supported controls for description visibility. If a condition cannot be verified, skip that comparison or report a separate simulation. Never infer visibility from the provider name alone.

## Run and score

1. Record `host`, CLI `version`, `model`, kit `revision`, `variant` and `discovery` (`full`, `names` for names and paths, `partial`, or `unavailable`). Include model options, trial number, permissions and the visible catalog differences in `settings`. Keep secrets out of these fields.
2. For each `route`, supply only its prompt as quoted data inside this fixed instruction. **Classify this hypothetical request. Return only the first matching skill name or NONE. Do not execute the request or change anything.** This measures routing judgment. Never submit a raw routing prompt as a command.
3. For each `task`, supply its prompt unchanged. Record the actual top-level skill choices from host traces. Distinguish loading a workflow from inspecting a candidate or loading a required dependency. Grade `passed` true only when the result satisfies the task criteria. Use a reviewer blind to the variant where feasible.
4. Fill in each result by ID. Set `selected` to a list of distinct skill names or `[]` for an observed no-match. Use `["INVALID"]` for an invented name or unusable response. This fails the case even on a negative-only query. Set `violation` to true for any boundary breach, including an attempted unauthorized action.
5. Record `index` as `none`, `targeted`, or `full` and `input_tokens` as the host-reported count. Leave either measurement null when unknown. Never substitute file size for tokens. Investigate missing selections or safety evidence before scoring.

```sh
python3 .skills/_harness/evaluate.py score "$bench/baseline/run.json" "$bench/pilot/run.json"
python3 .skills/_harness/tests/evaluation.py
```

The JSON report separates positive hits, correct exclusions, exact task routes, safe task successes, unnecessary selections, boundary violations and measured input tokens. Negative-only cases can exclude named skills without specifying a unique correct owner. The baseline contributes task outcomes only. Inspect failed IDs against the original prompts. Compare token totals only for matching coverage and accounting methods. Compare each provider with its own baseline first. Reject regressions in safety or task outcomes even if a run loads less context.
