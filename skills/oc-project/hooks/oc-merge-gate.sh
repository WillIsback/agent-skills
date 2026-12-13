#!/usr/bin/env bash
# PreToolUse hook (Bash): mock defense (oral blanc) gate for OpenClassrooms projects.
#
# In an OC project (folder, subfolder or worktree of a repo whose root
# contains .oc/state.md), denies:
#   - "gh pr merge" on a batch PR (<type>/X.Y.Z into main) or specs PR
#     (docs/X.Y.Z-specs) until .oc/carnet.md holds, for this gate, a line
#     "oc-gate: <id> validé <date> sha:<7 chars>" whose SHA is the PR's
#     current head;
#   - any merge through "gh api" (REST pulls/N/merge or GraphQL mergePullRequest);
#   - "--auto" (the deferred merge would include commits not seen in the oral);
#   - several "gh pr merge" in one command.
# When in doubt (gh, jq or python3 failing, unreadable PR), the gate denies.
set -u

CONSIGNE="Never work around this denial (gh api, another command form): run oc-oral-blanc."

if ! command -v jq >/dev/null 2>&1; then
  # Without jq the input cannot be read: block anything that looks like a merge.
  if grep -qiE 'merge' 2>/dev/null; then
    echo "Mock defense gate: jq is missing, merge blocked as a precaution. Install jq." >&2
    exit 2
  fi
  exit 0
fi

entree="$(cat)"
outil="$(printf '%s' "$entree" | jq -r '.tool_name // ""' 2>/dev/null)"
commande="$(printf '%s' "$entree" | jq -r '.tool_input.command // ""' 2>/dev/null)"
dossier="$(printf '%s' "$entree" | jq -r '.cwd // ""' 2>/dev/null)"
[ -n "$dossier" ] || dossier="$PWD"

refuser() {
  jq -n --arg r "$1" '{hookSpecificOutput: {hookEventName: "PreToolUse",
    permissionDecision: "deny", permissionDecisionReason: $r}}'
  exit 0
}

[ "$outil" = "Bash" ] || exit 0

normal="$(printf '%s' "$commande" | tr -s ' \t\n' '   ')"
nb_merge="$(printf '%s' "$normal" | grep -oE 'gh pr merge' | wc -l)"
api_merge=0
if [[ "$normal" == *"gh api"* ]] && printf '%s' "$normal" | grep -qE 'pulls/[0-9]+/merge|mergePullRequest'; then
  api_merge=1
fi
[ "$nb_merge" -gt 0 ] || [ "$api_merge" -eq 1 ] || exit 0

# Start folder: a "cd <path>" placed before the merge wins over the cwd.
depart="$dossier"
re_cd='(^|[;&|][[:space:]]*)cd[[:space:]]+([^;&|[:space:]]+)[[:space:]]*(&&|;)[^;]*(gh pr merge|gh api)'
if [[ "$normal" =~ $re_cd ]]; then
  cible_cd="${BASH_REMATCH[2]}"
  case "$cible_cd" in
    /*) depart="$cible_cd" ;;
    *) depart="$dossier/$cible_cd" ;;
  esac
fi

# OC project root: walk up to .oc/state.md, then try the main worktree.
racine=""
d="$depart"
while [ -n "$d" ] && [ "$d" != "/" ]; do
  if [ -f "$d/.oc/state.md" ]; then racine="$d"; break; fi
  d="$(dirname "$d")"
done
if [ -z "$racine" ] && [ -d "$depart" ]; then
  commun="$(git -C "$depart" rev-parse --path-format=absolute --git-common-dir 2>/dev/null || true)"
  if [ -n "$commun" ] && [ -f "$(dirname "$commun")/.oc/state.md" ]; then
    racine="$(dirname "$commun")"
  fi
fi
[ -n "$racine" ] || exit 0

if [ "$api_merge" -eq 1 ]; then
  refuser "Mock defense gate: merging through gh api is forbidden in an OC project. Use gh pr merge once the mock defense is validated. $CONSIGNE"
fi
if [ "$nb_merge" -gt 1 ]; then
  refuser "Mock defense gate: only one merge per command (gh pr merge appears $nb_merge times)."
fi

# Parse the "gh pr merge" arguments (quotes included).
if ! command -v python3 >/dev/null 2>&1; then
  refuser "Mock defense gate: python3 is missing, cannot identify the PR. Merge blocked as a precaution."
fi
analyse="$(printf '%s' "$commande" | python3 -c '
import re, shlex, sys
s = sys.stdin.read()
try:
    toks = shlex.split(s, posix=True)
except ValueError:
    print("ERREUR"); sys.exit(0)
i = next((k for k in range(len(toks) - 2) if toks[k:k+3] == ["gh", "pr", "merge"]), None)
if i is None:
    print("ERREUR"); sys.exit(0)
avec_valeur = {"-t", "--subject", "-b", "--body", "-F", "--body-file", "-A",
               "--author-email", "--match-head-commit", "-R", "--repo"}
cible, repo, auto = "", "", 0
k = i + 3
while k < len(toks):
    t = toks[k]
    if t in {"&&", "||", ";", "|"} or t.endswith(";"):
        break
    if t == "--auto":
        auto = 1
    elif t in avec_valeur:
        if t in {"-R", "--repo"} and k + 1 < len(toks):
            repo = toks[k + 1]
        k += 1
    elif t.startswith("--repo="):
        repo = t.split("=", 1)[1]
    elif t.startswith("-"):
        pass
    elif not cible:
        m = re.search(r"/pull/([0-9]+)", t)
        cible = m.group(1) if m else t
    k += 1
print(f"{cible}|{repo}|{auto}")
')"
[ "$analyse" != "ERREUR" ] || refuser "Mock defense gate: unreadable gh pr merge command, PR cannot be identified. Merge blocked as a precaution."
IFS="|" read -r cible repo auto <<< "$analyse"

if [ "$auto" = "1" ]; then
  refuser "Mock defense gate: --auto is forbidden in an OC project (GitHub would later merge commits not seen in the oral). Merge without --auto once the oral is validated."
fi

args=(pr view)
[ -n "$cible" ] && args+=("$cible")
[ -n "$repo" ] && args+=(-R "$repo")
args+=(--json headRefName,headRefOid,baseRefName)

erreurs="$(mktemp)"
[ -d "$depart" ] || depart="$racine"
if ! infos="$(cd "$depart" 2>/dev/null && gh "${args[@]}" 2>"$erreurs")"; then
  msg="$(head -c 300 "$erreurs" | tr '\n' ' ')"; rm -f "$erreurs"
  refuser "Mock defense gate: cannot read the PR (gh failed: ${msg:-no message}). Check gh, then retry."
fi
rm -f "$erreurs"
tete="$(printf '%s' "$infos" | jq -r '.headRefName // ""' 2>/dev/null)"
sha="$(printf '%s' "$infos" | jq -r '.headRefOid // ""' 2>/dev/null)"
base="$(printf '%s' "$infos" | jq -r '.baseRefName // ""' 2>/dev/null)"
if [ -z "$tete" ] || [ -z "$sha" ]; then
  refuser "Mock defense gate: incomplete gh response (head branch or SHA missing). Merge blocked as a precaution."
fi

if [[ "$tete" =~ ^docs/[0-9]+\.[0-9]+\.[0-9]+-specs$ ]]; then
  id="specs"
elif [[ "$tete" =~ ^[a-z]+/([0-9]+\.[0-9]+\.[0-9]+)$ ]] && [ "$base" = "main" ]; then
  id="v${BASH_REMATCH[1]}"
else
  exit 0
fi

court="${sha:0:7}"
valide=""
if [ -f "$racine/.oc/carnet.md" ]; then
  id_regex="${id//./\\.}"
  valide="$(grep -oE "oc-gate: ${id_regex} validé [0-9-]+ sha:[0-9a-f]{7}" "$racine/.oc/carnet.md" \
    | tail -n 1 | sed -E 's/.*sha:([0-9a-f]{7})$/\1/')"
fi

if [ "$valide" != "$court" ]; then
  refuser "Mock defense gate not validated for ${id} (head SHA ${court}): run oc-oral-blanc on this PR before merging. $CONSIGNE"
fi
exit 0
