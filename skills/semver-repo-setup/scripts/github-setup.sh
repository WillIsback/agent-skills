#!/usr/bin/env bash
# GitHub settings for the "semver version batches" workflow. Idempotent: every
# subcommand can be rerun without side effects.
#
# Usage: github-setup.sh -R <owner>/<repo> <command> [arguments]
#
#   repo [--private] [--description TXT]  creates the repo from the current folder (if missing),
#                                         pushes main, sets merge options and security
#   labels                                labels type:* , semver:* , dependencies
#   secrets KEY [KEY...]                  copies keys from .env to the repo secrets
#   milestones vX.Y.Z=YYYY-MM-DD[=desc]...  creates or updates dated milestones (batches)
#   project "Title"                       creates the Project (if missing), links it, sets Status;
#                                         prints its number on the last line
#   protect                               protects main with the workflows' "ci-*" jobs
#   checks                                prints the required checks derived from the workflows
#
# Prerequisites: gh authenticated with the repo, workflow and project scopes
#   (gh auth refresh -h github.com -s project).
set -euo pipefail

die() { echo "❌ $*" >&2; exit 1; }
REPO=""
if [ "${1:-}" = "-R" ]; then REPO="$2"; shift 2; fi
CMD="${1:-}"; shift || true
[ -n "$REPO" ] || REPO=$(gh repo view --json nameWithOwner --jq .nameWithOwner 2>/dev/null) \
  || die "unknown repo: pass -R <owner>/<repo>"
OWNER="${REPO%%/*}"

required_checks() {
  # Names of jobs (indent 4) starting with "ci-" in the workflows.
  grep -hE '^    name: ci-' .github/workflows/*.yml | sed -E 's/^    name: //; s/[[:space:]]+$//' | sort -u
}

cmd_repo() {
  local visibility="--public" description=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --private) visibility="--private" ;;
      --description) description="$2"; shift ;;
      *) die "unknown option: $1" ;;
    esac
    shift
  done
  if gh repo view "$REPO" >/dev/null 2>&1; then
    echo "= repo $REPO already exists"
  else
    git rev-parse HEAD >/dev/null 2>&1 || die "no commit: make a bootstrap commit on main first"
    gh repo create "$REPO" "$visibility" ${description:+--description "$description"} \
      --source . --remote origin --push
  fi
  gh repo edit "$REPO" --enable-auto-merge --delete-branch-on-merge --enable-squash-merge \
    --enable-merge-commit --enable-rebase-merge=false --enable-wiki=false >/dev/null
  gh api -X PUT "repos/$REPO/vulnerability-alerts" >/dev/null
  gh api -X PATCH "repos/$REPO" -f 'security_and_analysis[dependabot_security_updates][status]=enabled' >/dev/null \
    || echo "⚠️  Dependabot security updates not enabled (plan or visibility)"
  if [ "$visibility" = "--private" ]; then
    echo "⚠️  Private repo on a free plan: branch protection, CodeQL and Dependency Review"
    echo "    are not available — adapt the gates (see SKILL.md)."
  fi
  echo "✅ repo $REPO configured"
}

cmd_labels() {
  local l
  for l in "type:bug|d73a4a|Unexpected behavior or regression" \
           "type:feature|a2eeef|New feature (user story)" \
           "type:refactor|fbca04|Improvement without functional change" \
           "type:docs|0075ca|Documentation" \
           "type:chore|c5def5|Maintenance, CI/CD, dependencies" \
           "type:test|bfdadc|Tests" \
           "type:epic|3e4b9e|Functional parent issue (sub-issues = user stories)" \
           "dependencies|0366d6|Dependency update" \
           "semver:patch|0e8a16|Patch batch" "semver:minor|1d76db|Minor batch" "semver:major|b60205|Major batch"; do
    IFS='|' read -r name color desc <<<"$l"
    gh label create "$name" --color "$color" --description "$desc" -R "$REPO" --force >/dev/null
  done
  echo "✅ labels"
}

cmd_secrets() {
  [ -f .env ] || die ".env not found"
  local key value
  for key in "$@"; do
    value=$(grep -E "^${key}=" .env | tail -1 | cut -d= -f2- | sed -E 's/^["'\'']//; s/["'\'']$//')
    [ -n "$value" ] || die "$key missing or empty in .env"
    printf '%s' "$value" | gh secret set "$key" -R "$REPO"
  done
  echo "✅ secrets: $*"
}

cmd_milestones() {
  local spec title due desc number
  for spec in "$@"; do
    IFS='=' read -r title due desc <<<"$spec"
    number=$(gh api "repos/$REPO/milestones?state=all&per_page=100" \
      --jq ".[] | select(.title==\"$title\") | .number")
    if [ -z "$number" ]; then
      gh api "repos/$REPO/milestones" -f title="$title" -f due_on="${due}T23:59:59Z" \
        ${desc:+-f description="$desc"} >/dev/null
      echo "+ milestone $title ($due)"
    else
      gh api -X PATCH "repos/$REPO/milestones/$number" -f due_on="${due}T23:59:59Z" \
        ${desc:+-f description="$desc"} >/dev/null
      echo "= milestone $title updated ($due)"
    fi
  done
}

cmd_project() {
  local title="${1:?Project title required}" number field_id
  number=$(gh project list --owner "$OWNER" --format json --limit 200 \
    --jq ".projects[] | select(.title==\"$title\") | .number" | head -1)
  if [ -z "$number" ]; then
    number=$(gh project create --owner "$OWNER" --title "$title" --format json --jq .number)
    echo "+ project #$number \"$title\""
  else
    echo "= project #$number \"$title\" already exists"
  fi
  gh project link "$number" --owner "$OWNER" --repo "$REPO" >/dev/null 2>&1 || true
  field_id=$(gh project field-list "$number" --owner "$OWNER" --format json \
    --jq '.fields[] | select(.name=="Status") | .id')
  local current
  current=$(gh project field-list "$number" --owner "$OWNER" --format json \
    --jq '[.fields[] | select(.name=="Status") | .options[].name] | join("|")')
  if [ "$current" != "Backlog|Planned|In progress|In batch|Done" ]; then
    # Replacing the options resets the Status of existing items.
    # shellcheck disable=SC2016 # GraphQL variables, not shell
    gh api graphql -f f="$field_id" -f query='
      mutation($f: ID!) { updateProjectV2Field(input: { fieldId: $f, singleSelectOptions: [
        { name: "Backlog", color: GRAY, description: "Issue created, no milestone" },
        { name: "Planned", color: BLUE, description: "Attached to a milestone = version batch" },
        { name: "In progress", color: YELLOW, description: "Sub-branch <type>/<version>-<task> open" },
        { name: "In batch", color: PURPLE, description: "Sub-branch merged into the batch branch" },
        { name: "Done", color: GREEN, description: "Batch PR merged into main, issue closed" }
      ] }) { projectV2Field { ... on ProjectV2SingleSelectField { id } } } }' >/dev/null
    echo "+ Status columns configured"
  fi
  echo "✅ project https://github.com/users/$OWNER/projects/$number"
  echo "$number"
}

cmd_protect() {
  local checks payload
  checks=$(required_checks)
  [ -n "$checks" ] || die "no \"ci-*\" job found in .github/workflows"
  payload=$(jq -n --arg c "$checks" '{
    required_status_checks: { strict: false, contexts: ($c | split("\n")) },
    enforce_admins: true, required_pull_request_reviews: null, restrictions: null,
    required_linear_history: false, allow_force_pushes: false, allow_deletions: false,
    required_conversation_resolution: true }')
  printf '%s' "$payload" | gh api -X PUT "repos/$REPO/branches/main/protection" --input - >/dev/null
  echo "✅ main protected — required checks:"; sed 's/^/   - /' <<<"$checks"
}

case "$CMD" in
  repo) cmd_repo "$@" ;;
  labels) cmd_labels ;;
  secrets) cmd_secrets "$@" ;;
  milestones) cmd_milestones "$@" ;;
  project) cmd_project "$@" ;;
  protect) cmd_protect ;;
  checks) required_checks ;;
  *) sed -n '2,19p' "$0"; exit 1 ;;
esac
