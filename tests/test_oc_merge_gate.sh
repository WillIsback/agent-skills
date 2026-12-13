#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
HOOK="$REPO_ROOT/skills/oc-project/hooks/oc-merge-gate.sh"
export PATH="$REPO_ROOT/tests/fixtures:$PATH"
SHA_OK=3f2a9c1e0b9d8c7a6f5e4d3c2b1a0f9e8d7c6b5a

# projet <with_state:0|1> [carnet line] -> path of a temporary project
projet() {
  local d; d="$(mktemp -d)"
  if [ "$1" = 1 ]; then mkdir -p "$d/.oc"; printf -- '---\nphase: livraison\n---\n' > "$d/.oc/state.md"; fi
  if [ -n "${2:-}" ]; then printf '# Carnet\n%s\n' "$2" > "$d/.oc/carnet.md"; fi
  printf '%s' "$d"
}
# gate <cwd> <command> [tool_name]
gate() {
  jq -n --arg c "$2" --arg d "$1" --arg t "${3:-Bash}" \
    '{tool_name:$t, tool_input:{command:$c}, cwd:$d}' | bash "$HOOK" 2>/dev/null
}
pr() { export GH_STUB_JSON="{\"headRefName\":\"$1\",\"headRefOid\":\"$2\",\"baseRefName\":\"${3:-main}\"}"; }
decision() { printf '%s' "$1" | jq -r '.hookSpecificOutput.permissionDecision' 2>/dev/null; }
raison() { printf '%s' "$1" | jq -r '.hookSpecificOutput.permissionDecisionReason' 2>/dev/null; }
reset() { unset GH_STUB_EXIT; export GH_STUB_LOG; GH_STUB_LOG="$(mktemp)"; }

reset; d=$(projet 1); pr feat/0.3.0 $SHA_OK
assert_empty "$(gate "$d" "gh pr merge 5" Read)" "not_bash"
assert_empty "$(gate "$d" "git push")" "other_command"

reset; d=$(projet 0); pr feat/0.3.0 $SHA_OK
assert_empty "$(gate "$d" "gh pr merge 5")" "outside_project"
assert_empty "$(cat "$GH_STUB_LOG")" "outside_project: gh not called"

reset; d=$(projet 1); pr chore/outillage $SHA_OK
assert_empty "$(gate "$d" "gh pr merge 1 --squash")" "tooling_exempt"
pr dependabot/pip/x-1.2 $SHA_OK
assert_empty "$(gate "$d" "gh pr merge 7")" "dependabot_exempt"
pr feat/0.3.0-harden $SHA_OK feat/0.3.0
assert_empty "$(gate "$d" "gh pr merge 9")" "sub_branch_exempt"

reset; d=$(projet 1); pr feat/0.3.0 $SHA_OK
out=$(gate "$d" "gh pr merge 12 --squash")
assert_eq deny "$(decision "$out")" "batch_without_carnet: deny"
assert_contains "v0.3.0" "$(raison "$out")" "batch_without_carnet: reason"
assert_eq PreToolUse "$(printf '%s' "$out" | jq -r '.hookSpecificOutput.hookEventName' 2>/dev/null)" "hookEventName"

reset; d=$(projet 1 '<!-- oc-gate: v0.3.0 validé 2026-12-18 sha:3f2a9c1 -->'); pr feat/0.3.0 $SHA_OK
assert_empty "$(gate "$d" "gh pr merge 12 --squash")" "batch_valid"
pr feat/0.3.0 9999999aaaaaaa
assert_eq deny "$(decision "$(gate "$d" "gh pr merge 12")")" "stale_sha"

reset; d=$(projet 1 '<!-- oc-gate: specs validé 2026-12-01 sha:3f2a9c1 -->'); pr docs/0.2.0-specs $SHA_OK
assert_empty "$(gate "$d" "gh pr merge 4")" "specs_valid"

reset; d=$(projet 1 '<!-- oc-gate: v0.2.0 validé 2026-12-10 sha:3f2a9c1 -->'); pr feat/0.3.0 $SHA_OK
assert_eq deny "$(decision "$(gate "$d" "gh pr merge 12")")" "other_batch_does_not_count"

reset; d=$(projet 1 "$(printf '<!-- oc-gate: v0.3.0 validé 2026-12-18 sha:3f2a9c1 -->\n<!-- oc-gate: v0.3.0 validé 2026-12-19 sha:1111111 -->')"); pr feat/0.3.0 $SHA_OK
assert_eq deny "$(decision "$(gate "$d" "gh pr merge 12")")" "last_occurrence_wins"

reset; d=$(projet 1); export GH_STUB_EXIT=1
out=$(gate "$d" "gh pr merge 12")
assert_eq deny "$(decision "$out")" "gh_failure: deny"
assert_contains "gh failed" "$(raison "$out")" "gh_failure: reason"

reset; d=$(projet 1 '<!-- oc-gate: v0.3.0 validé 2026-12-18 sha:3f2a9c1 -->'); pr feat/0.3.0 $SHA_OK
gate "$d" "gh pr merge 81 -R o/r --squash" >/dev/null
assert_contains "pr view 81 -R o/r" "$(cat "$GH_STUB_LOG")" "number_and_repo_passed"
gate "$d" "cd x && gh pr merge --repo o/r" >/dev/null
assert_contains "pr view -R o/r" "$(cat "$GH_STUB_LOG")" "long_repo_without_number"

# --- Fixes from the final review ---
reset(){ unset GH_STUB_EXIT GH_STUB_JSON_ARG; export GH_STUB_LOG; GH_STUB_LOG="$(mktemp)"; }
lot_non_valide='{"headRefName":"feat/0.4.0","headRefOid":"4444444aaaa","baseRefName":"main"}'

# C1: cwd in a project subfolder
reset; d=$(projet 1); mkdir -p "$d/apps/api"; pr feat/0.3.0 $SHA_OK
assert_eq deny "$(decision "$(gate "$d/apps/api" "gh pr merge 12")")" "subfolder: gate applied"
# C1: "cd <project> && gh pr merge" from elsewhere
reset; d=$(projet 1); pr feat/0.3.0 $SHA_OK
assert_eq deny "$(decision "$(gate /tmp "cd $d && gh pr merge 12")")" "cd_prefix: gate applied"
# C1: git worktree (without .oc/) of the main project
reset; d=$(projet 1); ( cd "$d" && git init -q -b main && printf '.oc/\n' > .gitignore && git add .gitignore && git -c user.email=t@t -c user.name=t commit -qm init && git worktree add -q "$d-wt" -b feat/0.3.0 ) >/dev/null 2>&1
pr feat/0.3.0 $SHA_OK
assert_eq deny "$(decision "$(gate "$d-wt" "gh pr merge 12")")" "worktree: gate applied"

# C2: the merged PR is the one named, even after options
reset; d=$(projet 1 '<!-- oc-gate: v0.3.0 validé 2026-12-18 sha:3f2a9c1 -->'); pr chore/outillage $SHA_OK
export GH_STUB_JSON_ARG="$lot_non_valide"
assert_eq deny "$(decision "$(gate "$d" "gh pr merge --squash 14")")" "options_before_number"
assert_contains "pr view 14" "$(cat "$GH_STUB_LOG")" "options_before_number: PR 14 read"
assert_eq deny "$(decision "$(gate "$d" "gh pr merge -s -d -t 'long title' 14")")" "option_with_value"
assert_eq deny "$(decision "$(gate "$d" "gh pr merge https://github.com/o/r/pull/14 --squash")")" "url"
assert_contains "pr view 14" "$(tail -n1 "$GH_STUB_LOG")" "url: number extracted"
assert_eq deny "$(decision "$(gate "$d" "gh pr merge feat/0.4.0")")" "branch_name"
assert_contains "pr view feat/0.4.0" "$(tail -n1 "$GH_STUB_LOG")" "branch_name: passed"
out=$(gate "$d" "gh pr merge 3 && gh pr merge 12")
assert_eq deny "$(decision "$out")" "two_merges: deny"
assert_contains "only one" "$(raison "$out")" "two_merges: reason"

# I3: other forms
reset; d=$(projet 1); pr feat/0.3.0 $SHA_OK
assert_eq deny "$(decision "$(gate "$d" "gh  pr   merge 12")")" "multiple_spaces"
assert_eq deny "$(decision "$(gate "$d" "gh api -X PUT repos/o/r/pulls/12/merge")")" "gh_api_merge"
assert_eq deny "$(decision "$(gate "$d" "gh api graphql -f query='mutation { mergePullRequest(input:{}) { clientMutationId } }'")")" "gh_api_graphql"
assert_empty "$(gate "$d" "gh api repos/o/r/pulls/12")" "gh_api_read_allowed"

# I4: --auto denied even with a validated gate
reset; d=$(projet 1 '<!-- oc-gate: v0.3.0 validé 2026-12-18 sha:3f2a9c1 -->'); pr feat/0.3.0 $SHA_OK
out=$(gate "$d" "gh pr merge 12 --auto --squash")
assert_eq deny "$(decision "$out")" "auto_denied"
assert_contains "--auto" "$(raison "$out")" "auto_denied: reason"

# I5: every <type>/X.Y.Z batch into main goes through the gate
reset; d=$(projet 1); pr docs/0.5.0 $SHA_OK
assert_eq deny "$(decision "$(gate "$d" "gh pr merge 20")")" "docs_batch_gated"
pr chore/0.5.1 $SHA_OK
assert_eq deny "$(decision "$(gate "$d" "gh pr merge 21")")" "chore_batch_gated"

# Regrade: gh JSON without headRefName → deny (no silent exemption)
reset; d=$(projet 1); export GH_STUB_JSON='{"message":"Not Found"}'
assert_eq deny "$(decision "$(gate "$d" "gh pr merge 12")")" "incomplete_json_denied"
# Regrade: gh error echoed in the reason
reset; d=$(projet 1); export GH_STUB_EXIT=1; stub_err="$(gh 2>&1 >/dev/null)"  # the stub's own error
{ [ -n "$stub_err" ] && _ok || _ko "gh stub error message"; }; assert_contains "$stub_err" "$(raison "$(gate "$d" "gh pr merge 12")")" "gh_error_in_reason"

finish
