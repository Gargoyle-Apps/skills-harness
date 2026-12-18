#!/bin/bash
set -euo pipefail

# Exercise the real validator against a disposable consumer under Bash 3.2.
harness="$(cd "$(dirname "$0")/.." && pwd -P)"
test_root="$(mktemp -d "${TMPDIR:-/tmp}/skills-activation.XXXXXX")"
trap 'rm -rf "$test_root"' EXIT HUP INT TERM
export SKILLS_REPO_ROOT="$test_root" SKILLS_CHECK_KIT_SURFACES=0 SKILLS_AUTO_LINK=0
export SKILLS_DIR="$test_root/_skills" SKILLS_META="$test_root/_meta.yml" SKILLS_INDEX="$test_root/_index.md"
printf 'role: consumer\nkit_version: "0.0.0"\n' > "$SKILLS_META"
printf '# Skills\n\n| name | description | triggers |\n|---|---|---|\n' > "$SKILLS_INDEX"
out="$test_root/out"
log="$test_root/log"
fail() { printf 'not ok - %s\n' "$1" >&2; cat "$out" "$log" >&2; exit 1; }
run_check() { /bin/bash "$harness/check.sh" --quiet "$@" > "$out" 2> "$log"; }

make_skill() {
  mkdir -p "$SKILLS_DIR/$1/references"
  printf '%s\n' '---' "name: $1" "description: Test $1" 'triggers: []' \
    "dependencies: $2" 'version: "1.0.0"' '---' > "$SKILLS_DIR/$1/SKILL.md"
}
make_skill demo '[left, right]'
make_skill left '[core]'
make_skill right '[core]'
make_skill unrelated '[]'
mkdir -p "$test_root/physical"
ln -s ../physical "$SKILLS_DIR/core"
make_skill core '[left]'
/bin/bash "$harness/build-index.sh" --write > "$test_root/build"

refs="$SKILLS_DIR/core/references"
manifest="$refs/activation.tsv"
mkdir -p "$refs/nested"
printf '1234' > "$refs/common.md"
printf '1234567' > "$refs/nested/run.md"
printf '123456' > "$refs/other.md"
printf '# Whole-file reads\n\nalways\treferences/common.md\r\nrun\treferences/common.md\nrun\treferences/nested/run.md\nrun\treferences/nested/run.md\nother\treferences/other.md' > "$manifest"
printf '123' > "$SKILLS_DIR/left/references/common.md"
printf 'always\treferences/common.md\n' > "$SKILLS_DIR/left/references/activation.tsv"
printf '12' > "$SKILLS_DIR/right/references/run.md"
printf 'run\treferences/run.md\n' > "$SKILLS_DIR/right/references/activation.tsv"

bodies="$(cat "$SKILLS_DIR"/{demo,left,right,core}/SKILL.md | wc -c | tr -d ' ')"
base=$((bodies + 7))
export SKILLS_TRANSITIVE_WARN_BYTES=$((base + 6)) SKILLS_NATIVE_METADATA_LIMIT=0
run_check --context || fail 'valid declarations'
grep -Fq "demo: $base bytes (SKILL.md with dependencies $bodies + required references 7) | if run: $((base + 9)) bytes (+9 references) | if other: $((base + 6)) bytes (+6 references)" "$out" || fail 'deduplicated diamond, separate modes and shared labels'
if grep -F 'unrelated:' "$out" | grep -q 'if '; then fail 'unrelated skill inherits no modes'; fi
grep -q 'dependency cycle detected:' "$log" || fail 'cycle still diagnosed'
grep -Fq "demo if run: $((base + 9)) bytes exceeds activation threshold $((base + 6))" "$log" || fail 'conditional read crosses threshold'
if grep -Fq 'required references' "$log"; then fail 'no duplicated context details in warnings'; fi
grep -Fq 'names and paths 182 characters, with descriptions 238 characters' "$out" || fail 'both discovery profiles'
index_bytes="$(wc -c < "$SKILLS_INDEX" | tr -d ' ')"
grep -Fq "Fallback root index: $index_bytes bytes" "$out" || fail 'root index cost'
grep -q 'native skill metadata estimate:' "$log" || fail 'configured discovery threshold'
run_check || fail 'normal warnings'
grep -Fq "for demo: $base bytes" "$log" || fail 'default warnings include baseline'
grep -Fq "if run: $((base + 9)) bytes" "$log" || fail 'default warnings include conditional estimates'
printf 'ok - discovery profiles and conditional, transitive reference estimates\n'

export SKILLS_TRANSITIVE_WARN_BYTES=$((base + 9)) SKILLS_NATIVE_METADATA_LIMIT=9999
run_check || fail 'quiet threshold check'
[[ ! -s "$out" ]] || fail 'no context report unless requested'
if grep -Eq 'activation estimate|native skill metadata estimate' "$log"; then fail 'equal and below thresholds'; fi

ln -s nested "$refs/alias"
ln -s common.md "$refs/link.md"
printf 'always\treferences/../SKILL.md\nalways\t/absolute\nalways\treferences/not-found.md\nalways\treferences/alias/run.md\nalways\treferences/link.md\nmalformed\n' > "$manifest"
if run_check; then fail 'malformed and unsafe declarations should fail'; fi
for row in 1 2 3 4 5 6; do
  grep -Fq "core/references/activation.tsv:$row:" "$log" || fail "invalid declaration $row"
done
mv "$manifest" "$test_root/invalid"
ln -s "$test_root/invalid" "$manifest"
if run_check; then fail 'symlinked manifest should fail'; fi
grep -Fq 'activation.tsv must be a readable regular file without symlinks' "$log" || fail 'manifest symlink diagnostic'
printf 'ok - thresholds, quiet output and invalid declaration diagnostics\n'
