#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
SCRIPT="$REPO_ROOT/skills/oc-project/scripts/install-hooks.sh"
d="$(mktemp -d)"; S="$d/settings.json"
cat > "$S" <<'JSON'
{"env":{"A":"1"},"permissions":{"allow":["Bash(ls)"]},
 "hooks":{"UserPromptSubmit":[{"hooks":[{"type":"command","command":"codegraph prompt-hook"}]}]}}
JSON
chmod 664 "$S"
orig_env="$(jq -S '.env, .permissions' "$S")"

bash "$SCRIPT" --settings "$S" >/dev/null 2>&1
assert_eq 0 $? "first install: exit 0"
assert_eq 2 "$(jq '.hooks.UserPromptSubmit | length' "$S")" "UserPromptSubmit: codegraph + oc-trigger"
assert_eq 1 "$(jq '[.hooks.UserPromptSubmit[].hooks[].command | select(. == "codegraph prompt-hook")] | length' "$S")" "codegraph kept"
assert_eq 1 "$(jq '[.hooks.UserPromptSubmit[].hooks[].command | select(endswith("/hooks/oc-trigger.sh"))] | length' "$S")" "oc-trigger added"
assert_eq 1 "$(jq '.hooks.PreToolUse | length' "$S")" "PreToolUse: one entry"
assert_eq Bash "$(jq -r '.hooks.PreToolUse[0].matcher' "$S")" "matcher Bash"
assert_contains "/hooks/oc-merge-gate.sh" "$(jq -r '.hooks.PreToolUse[0].hooks[0].command' "$S")" "oc-merge-gate added"
assert_eq "$orig_env" "$(jq -S '.env, .permissions' "$S")" "env and permissions intact"
[ -f "$S.bak-oc" ] && _ok || _ko ".bak-oc backup"
assert_eq 664 "$(stat -c %a "$S")" "file mode kept"
cmd="$(jq -r '.hooks.PreToolUse[0].hooks[0].command' "$S")"
[ -x "$cmd" ] && _ok || _ko "absolute, executable hook path" "$cmd"

out="$(bash "$SCRIPT" --settings "$S" 2>&1)"
assert_contains "already installed" "$out" "second install: message"
assert_eq 2 "$(jq '.hooks.UserPromptSubmit | length' "$S")" "idempotent UserPromptSubmit"
assert_eq 1 "$(jq '.hooks.PreToolUse | length' "$S")" "idempotent PreToolUse"

N="$d/new/settings.json"
bash "$SCRIPT" --settings "$N" >/dev/null 2>&1
assert_eq 1 "$(jq '.hooks.UserPromptSubmit | length' "$N")" "missing file: created with oc-trigger"
assert_eq 1 "$(jq '.hooks.PreToolUse | length' "$N")" "missing file: created with oc-merge-gate"

finish
