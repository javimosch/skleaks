#!/bin/sh
# Runs the binary against fake secrets in a throwaway HOME.
cd "$(dirname "$0")/.." || exit 1
bin="$PWD/skleaks"
T=$(mktemp -d); trap 'chmod -R u+rwx "$T"; rm -rf "$T"' EXIT
export HOME="$T"
fails=0
check(){ if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2' want '$3'"; fails=1; fi; }
run(){ timeout 20 "$bin" "$@" > "$T/out" 2> "$T/err"; code=$?; }

run scan; check "no folders is incomplete" "$code" 93
mkdir -p "$T/.agents/skills/demo/node_modules" "$T/.claude"
ln -s "$T/.agents/skills" "$T/.claude/skills"
echo "hello world, nothing here" > "$T/.agents/skills/demo/SKILL.md"
run scan; check "clean" "$code" 0
check "alias skipped" "$(jq -r '[.roots[]|select(.status=="alias")]|length' "$T/out")" 1

body="Zq7mK2vT9xLpR4wB8nD3""fH6jS1cY5gA0eU"; pw="Sup3r""Pass9x"
printf 'a ghp_%s\npass''word=%s\nmail bob@corp.io\n' "$body" "$pw" > "$T/.agents/skills/demo/notes.md"
printf 'x\0ghp_%s' "$body" > "$T/.agents/skills/demo/blob.bin"
echo "ghp_$body" > "$T/.agents/skills/demo/node_modules/x"
ln -s "$T/.agents/skills" "$T/.agents/skills/demo/loop"
ln -s "$T/.agents/skills/demo/notes.md" "$T/.agents/skills/demo/again.md"
run scan; check "findings" "$code" 92
check "high+medium once each" "$(jq -c '[.findings[].rule]' "$T/out")" '["github-token","secret-assignment"]'
check "low hidden" "$(jq .summary.hidden_below_min "$T/out")" 1
for f in json md; do run scan --include-low --format $f
  check "$f has no values" "$(grep -c -e "$body" -e "$pw" -e bob@corp "$T/out" "$T/err" | cut -d: -f2 | paste -sd+ | bc)" 0; done
run scan --out "$T/r.json"; check "report is private" "$(stat -c %a "$T/r.json")" 600
check "key is private" "$(stat -c %a "$T/.config/skleaks/key")" 600
ln -s "$T" "$T/.agents/skills/demo/home"
run scan; check "link to HOME refused" "$code" 93
rm "$T/.agents/skills/demo/home"
echo x > "$T/.agents/skills/demo/locked"; chmod 000 "$T/.agents/skills/demo/locked"
run scan; check "unreadable is incomplete" "$code" 93
rm -f "$T/.agents/skills/demo/locked"
mkfifo "$T/.agents/skills/demo/pipe"; run scan; check "fifo does not hang" "$code" 92
run scan --nope; check "bad flag" "$code" 80

PATH_WAS=$PATH; PATH=/usr/bin:/bin
run skill status; check "warns when not on PATH" "$(jq .on_path "$T/out")/$(grep -c 'needs skleaks on PATH' "$T/err")" false/1
mkdir -p "$T/bin"; cp "$bin" "$T/bin/"; PATH="$T/bin:$PATH"
run skill status; check "no warning when on PATH" "$(jq .on_path "$T/out")" true
PATH=$PATH_WAS
run skill install --dry-run; check "dry run writes nothing" "$(ls "$T/.agents/skills")" demo
run skill install; check "install once for aliased roots" "$(jq -c '[.targets[].state]' "$T/out")" '["written"]'
run skill install; check "idempotent" "$(jq -c '[.targets[].state]' "$T/out")" '["unchanged"]'
echo edit >> "$T/.agents/skills/find-skills-leaks/SKILL.md"
run skill install; check "keeps edits" "$code" 91
run skill install --force; check "force" "$code" 0
run scan --path "$T/.agents/skills/find-skills-leaks" --include-low; check "own skill is clean" "$code" 0
rm "$T/.claude/skills"; mkdir "$T/.claude/skills"
run skill install; check "two real roots" "$(jq '.targets|length' "$T/out")" 2
exit $fails
