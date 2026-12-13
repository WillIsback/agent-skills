#!/usr/bin/env bash
# A broken hook blocks every command (bash exits 2 on a syntax error, a code
# Claude Code reads as a denial): check syntax and unexpected outputs.
source "$(dirname "$0")/lib.sh"
HOOKS="$REPO_ROOT/skills/oc-project/hooks"

for h in "$HOOKS"/*.sh "$REPO_ROOT"/skills/oc-project/scripts/*.sh; do
  bash -n "$h" 2>/dev/null && _ok || _ko "syntax: $(basename "$h")"
done

for h in "$HOOKS"/*.sh; do
  for entree in '' 'not json' '{}' '{"tool_name":"Bash","tool_input":{"command":"ls"},"cwd":"/tmp"}'; do
    printf '%s' "$entree" | bash "$h" >/dev/null 2>&1
    assert_eq 0 $? "$(basename "$h") exits 0 on '$entree'"
  done
done

# Without jq: the gate blocks a merge (exit 2), lets the rest through.
bin="$(mktemp -d)"
for c in bash cat grep dirname tr wc sed head mktemp rm git python3; do
  p="$(command -v "$c")" && ln -s "$p" "$bin/$c"
done
printf '%s' '{"tool_name":"Bash","tool_input":{"command":"gh pr merge 3"},"cwd":"/tmp"}' | PATH="$bin" bash "$HOOKS/oc-merge-gate.sh" >/dev/null 2>&1
assert_eq 2 $? "without jq: merge blocked"
printf '%s' '{"tool_name":"Bash","tool_input":{"command":"ls"},"cwd":"/tmp"}' | PATH="$bin" bash "$HOOKS/oc-merge-gate.sh" >/dev/null 2>&1
assert_eq 0 $? "without jq: ordinary command allowed"

finish
