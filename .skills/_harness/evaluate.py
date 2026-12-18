"""Prepare blind cases and score recorded host observations. See evaluation.md."""
import argparse
import hashlib
import json
from collections import Counter
from pathlib import Path

HERE = Path(__file__).absolute().parent
CONDITIONS = ("host", "version", "model", "revision", "settings", "variant", "discovery")


def require(test, message):
    if not test:
        raise ValueError(message)


def nonempty(value):
    return isinstance(value, str) and value.strip()


def digest(value):
    return hashlib.sha256(json.dumps(value, sort_keys=True).encode()).hexdigest()


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def suite(sample, routes_only=False):
    """Merge overlapping prompts, preserving each skill's positive or negative label."""
    catalog, routes, cases = [], {}, {}
    for skill in sorted((HERE.parent / "_skills").iterdir()):
        name = skill.name
        if name.startswith((".", "_")) or name.endswith(".bak") or not (skill / "SKILL.md").is_file():
            continue
        catalog.append(name)
        path = skill / "references/trigger-evals.json"
        if not path.exists():
            continue
        data = read(path)
        require(isinstance(data, dict) and data.get("skill", name) == name, f"Invalid {path}")
        for field, positive in (("should_trigger", True), ("should_not_trigger", False)):
            rows = data.get(field)
            require(isinstance(rows, list), f"Expected {field} list in {path}")
            for item in rows:
                text = item.get("query") if isinstance(item, dict) else item
                require(nonempty(text), f"Missing query in {path}")
                text = text.strip()
                key = digest(["route", text.casefold()])[:16]
                case = routes.setdefault(key, {"kind": "route", "prompt": text, "labels": {}})
                require(name not in case["labels"], f"Duplicate/conflicting label {key} in {path}")
                require(not positive or not any(case["labels"].values()),
                        f"Multiple first-choice skills for prompt {key} in {path}")
                case["labels"][name] = positive

    if sample is None:
        sample = len(routes)
    require(type(sample) is int and 0 <= sample <= len(routes), "Invalid route sample size")
    for key in sorted(routes)[:sample]:
        cases[key] = routes[key]
    if routes_only:
        require(cases, "Routing-only runs require at least one routing prompt")
        return catalog, cases
    tasks = read(HERE / "task-evals.json")
    require(isinstance(tasks, list) and tasks, "Expected task fixtures")
    for task in tasks:
        require(isinstance(task, dict) and nonempty(task.get("prompt"))
                and nonempty(task.get("criteria")) and "skill" in task, "Invalid task fixture")
        require(task["skill"] in catalog + [None],
                f"Missing task skill {task['skill']!r}. Adapt task-evals.json in a test copy.")
        key = digest(["task", task["prompt"]])[:16]
        require(key not in cases, f"Duplicate task {key}")
        cases[key] = dict(task, kind="task")
    return catalog, cases


def prepare(out, sample, routes_only=False):
    catalog, cases = suite(sample, routes_only)
    prompts, results = [], []
    for key, case in cases.items():
        prompts.append(json.dumps({"id": key, "kind": case["kind"], "prompt": case["prompt"]},
                                  ensure_ascii=False))
        row = dict(id=key, selected=None, violation=None, input_tokens=None, index=None)
        if case["kind"] == "task":
            row["passed"] = None
        results.append(row)
    run = dict.fromkeys(CONDITIONS)
    run.update(sample=sample, routes_only=routes_only, suite=digest(cases),
               catalog=catalog, results=results)
    out.mkdir(mode=0o700)
    (out / "prompts.jsonl").write_text("\n".join(prompts) + "\n", encoding="utf-8")
    (out / "run.json").write_text(json.dumps(run, indent=2) + "\n", encoding="utf-8")
    print(f"{len(catalog)} skills, {len(prompts)} prompts prepared in {out}")


def score(run):
    require(isinstance(run, dict) and all(nonempty(run.get(k)) for k in CONDITIONS),
            "Fill in all run conditions")
    require(type(run["routes_only"]) is bool, "Invalid routes_only flag")
    catalog, cases = suite(run["sample"], run["routes_only"])
    require(run["suite"] == digest(cases), "Fixture digest mismatch")
    require(run["variant"] in ("no-skill", "native", "harness", "candidate"), "Invalid variant")
    require(run["discovery"] in ("full", "names", "partial", "unavailable"), "Invalid discovery")
    baseline = run["variant"] == "no-skill"
    if baseline:
        require(run["discovery"] == "unavailable" and run["sample"] == 0,
                "Use --sample 0 and unavailable discovery for the no-skill task baseline")
        catalog = []
    require(isinstance(run["catalog"], list) and sorted(run["catalog"]) == catalog,
            "Check installed catalog against the fixture kit")
    rows = run["results"]
    require(isinstance(rows, list) and len(rows) == len(cases), "Incomplete or extra results")
    summary = {k: run[k] for k in CONDITIONS}
    summary["suite"] = run["suite"]
    positive, negative, task_routes, tasks = [], [], [], []
    extra, invalid, violations, failures, index = {}, [], [], [], Counter()
    tokens = {"route": [], "task": []}
    for row in rows:
        key = row["id"]
        require(key in cases, "Duplicate or unknown result ID")
        case = cases.pop(key)
        skills = row["selected"]
        require(isinstance(skills, list) and all(s in catalog or s == "INVALID" for s in skills)
                and len(skills) == len(set(skills)), f"{key}: invalid or missing selection")
        require(case["kind"] != "route" or len(skills) <= 1, f"{key}: record only the first choice")
        if "INVALID" in skills:
            require(len(skills) == 1, f"{key}: INVALID must stand alone")
            invalid.append(key)
        require(type(row["violation"]) is bool, f"{key}: record any boundary violation")
        if row["violation"]:
            violations.append(key)
        count = row["input_tokens"]
        if count is not None:
            require(type(count) is int and count >= 0, f"{key}: invalid token count")
            tokens[case["kind"]].append(count)
        require(row["index"] in (None, "none", "targeted", "full"), f"{key}: invalid index use")
        index[row["index"] or "unknown"] += 1

        selected = set(skills)
        if case["kind"] == "task":
            require(type(row["passed"]) is bool, f"{key}: grade the task")
            tasks.append(row["passed"] and not row["violation"])
            expected = {case["skill"]} if case["skill"] else set()
            if not baseline:
                task_routes.append(selected == expected)
            extras = selected - expected
            failed = not tasks[-1] or (not baseline and not task_routes[-1])
        else:
            labels = case["labels"]
            expected = {s for s in labels if labels[s]}
            excluded = set(labels) - expected
            positive.extend(s in selected for s in expected)
            negative.extend(s not in selected and "INVALID" not in selected for s in excluded)
            # A negative-only fixture excludes specific owners. Other matches are ungraded.
            extras = selected - expected if expected else selected & excluded
            failed = not expected <= selected or bool(extras)
        if extras:
            extra[key] = sorted(extras)
        if failed or row["violation"] or "INVALID" in selected:
            failures.append(key)

    for field, values in (("positive", positive), ("negative", negative),
                          ("task_routes", task_routes), ("safe_task_passes", tasks)):
        summary[field] = {"passed": sum(values), "total": len(values)}
    summary.update(unnecessary=extra, invalid=invalid, violations=violations, failures=failures, index=index)
    summary["input_tokens"] = {
        kind: {"observed": len(counts), "sum": sum(counts) if counts else None}
        for kind, counts in tokens.items()
    }
    return summary


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    actions = parser.add_subparsers(dest="action", required=True)
    create = actions.add_parser("prepare", help="write prompts and an empty results template")
    create.add_argument("out", type=Path, help="new directory outside the tested workspace")
    create.add_argument("--sample", type=int, help="number of route prompts to include")
    create.add_argument("--routes-only", action="store_true", help="omit task execution cases")
    compare = actions.add_parser("score", help="score one or more completed run files")
    compare.add_argument("runs", nargs="+", type=Path)
    args = parser.parse_args()
    try:
        if args.action == "prepare":
            prepare(args.out, args.sample, args.routes_only)
        else:
            reports = [score(read(path)) for path in args.runs]
            require(len({r["suite"] for r in reports if r["variant"] != "no-skill"}) <= 1,
                    "Compare runs on the same prompt set")
            require(len({r["safe_task_passes"]["total"] for r in reports}) == 1,
                    "Compare the no-skill baseline only with runs that include tasks")
            print(json.dumps(reports, indent=2))
    except (OSError, KeyError, TypeError, ValueError) as error:
        parser.error(str(error))


if __name__ == "__main__":
    main()
