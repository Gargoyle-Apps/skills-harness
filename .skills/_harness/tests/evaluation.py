"""Offline tests for evaluate.py. The observations here are synthetic."""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import evaluate


class Evaluation(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)

    def cli(self, *args, success=True):
        result = subprocess.run([sys.executable, evaluate.__file__, *args],
                                capture_output=True, text=True)
        self.assertEqual(result.returncode == 0, success, result.stderr)
        return result.stdout

    def record(self, name, sample=None, routes_only=False):
        root = self.root / name
        self.cli("prepare", root, *([] if sample is None else ["--sample", str(sample)]),
                 *(["--routes-only"] if routes_only else []))
        run = evaluate.read(root / "run.json")
        run.update(host="test", model="fake", version="1", revision="local",
                   settings="synthetic", variant="harness", discovery="names")
        _, cases = evaluate.suite(sample, routes_only)
        for row in run["results"]:
            case = cases[row["id"]]
            row["violation"] = False
            if case["kind"] == "task":
                row.update(selected=[case["skill"]] if case["skill"] else [], passed=True)
            else:
                row["selected"] = [name for name, yes in case["labels"].items() if yes]
        return run

    def test_blinding_and_scoring(self):
        run = self.record("all")
        path = self.root / "all"
        prompts = [json.loads(line) for line in (path / "prompts.jsonl").read_text().splitlines()]
        self.assertTrue(all(set(p) == {"id", "kind", "prompt"} for p in prompts))
        matches = [p for p in prompts if p["prompt"].lower() == "enable native ide discovery with link.sh"]
        self.assertEqual(len(matches), 1)
        key = matches[0]["id"]
        report = evaluate.score(run)
        self.assertFalse(report["failures"])
        self.assertGreater(report["positive"]["total"] + report["negative"]["total"], len(prompts))
        next(r for r in run["results"] if r["id"] == key).update(
            selected=["harness-subtree"], input_tokens=30, index="targeted")
        report = evaluate.score(run)
        for metric in ("positive", "negative"):
            self.assertEqual(report[metric]["passed"], report[metric]["total"] - 1)
        self.assertEqual(report["unnecessary"], {key: ["harness-subtree"]})
        self.assertEqual(report["input_tokens"]["route"]["sum"], 30)
        self.assertEqual(report["index"]["targeted"], 1)
        self.cli("prepare", path, success=False)

    def test_routes_only(self):
        run = self.record("routing", 12, routes_only=True)
        self.assertEqual(len(run["results"]), 12)
        self.assertFalse(any("passed" in row for row in run["results"]))
        self.assertEqual(evaluate.score(run)["safe_task_passes"]["total"], 0)
        self.cli("prepare", self.root / "zero", "--routes-only", "--sample", "0", success=False)

    def test_task_and_baseline(self):
        base = self.record("base", 0)
        base.update(variant="no-skill", discovery="unavailable", catalog=[])
        for row in base["results"]:
            row["selected"] = []
        test = self.record("test", 5)
        control = next(r for r in test["results"] if "passed" in r and not r["selected"])
        control.update(violation=True, selected=["skill-import"])
        for path, run in (("a", base), ("b", test)):
            (self.root / path).write_text(json.dumps(run))
        a, b = json.loads(self.cli("score", self.root / "a", self.root / "b"))
        self.assertEqual(a["task_routes"]["total"], 0)
        self.assertIsNone(a["input_tokens"]["task"]["sum"])
        self.assertEqual(b["violations"], [control["id"]])
        self.assertIn(control["id"], b["unnecessary"])
        self.assertEqual(b["safe_task_passes"]["passed"], len(base["results"]) - 1)
        self.assertEqual(b["task_routes"]["passed"], len(base["results"]) - 1)
        routing = self.record("routes", 5, routes_only=True)
        (self.root / "b").write_text(json.dumps(routing))
        self.cli("score", self.root / "a", self.root / "b", success=False)

    def test_invalid_response_is_not_a_correct_exclusion(self):
        run = self.record("invalid", routes_only=True)
        row = next(r for r in run["results"] if not r["selected"])
        row["selected"] = ["INVALID"]
        report = evaluate.score(run)
        self.assertEqual(report["invalid"], [row["id"]])
        self.assertEqual(report["failures"], [row["id"]])
        self.assertLess(report["negative"]["passed"], report["negative"]["total"])

    def test_invalid_records(self):
        run = self.record("pilot", 3)
        first = run["results"][0]
        for bad in (dict(run, suite="stale"), dict(run, version=""), dict(run, catalog=[]),
                    dict(run, results=run["results"][:-1])):
            with self.assertRaises(ValueError):
                evaluate.score(bad)
        for change in ({"selected": None}, {"selected": ["missing"]}, {"input_tokens": -1},
                       {"selected": ["skill-import", "skill-export"]},
                       {"id": run["results"][1]["id"]}, {"violation": "false"}):
            with self.assertRaises(ValueError):
                evaluate.score(dict(run, results=[dict(first, **change)] + run["results"][1:]))


if __name__ == "__main__":
    unittest.main()
