---
name: semver-repo-setup
description: End-to-end setup of a new repository with William's "semver version batches" workflow (WillIsback) - tooling files (optimized CI/CD, templates, security, CodeGraph, Aikido, CodeQL), GitHub repository and settings, main protection, kanban Project, then a backlog of epics -> user stories sorted into dated batches from a brief. Use when asked to prepare, initialize or "set up" a project or repository with this workflow.
---

# Setting up a "semver version batches" repository

This skill **installs** the workflow described by the `semver-batch-workflow` skill (read
it for the working rules). Reply to the user and write all generated content (issues,
docs, PRs) in the user's language.

Provided tools (paths relative to this folder):

- `scripts/scaffold.py`: generates the files from `assets/` (layers `common` →
  `<profile>` → `<profile>-docker`), replaces the variables, removes unused blocks. Never
  replaces an existing file without `--force`. `--help` for options.
- `scripts/github-setup.sh`: idempotent GitHub settings (`repo`, `labels`, `secrets`,
  `milestones`, `project`, `protect`, `checks`).

Available profiles: `python-uv` (ruff, mypy strict, pytest + coverage, hatch-vcs,
`--docker` option: FastAPI `/health` API + GHCR image). For another stack: generate
`python-uv`, then rewrite `ci-code-quality`, `ci-test`, `ci-codeql`, `dependabot.yml`,
`.gitignore` and the Dockerfile for the stack, keeping the `ci-*` job names, the path
filters and the caches (see §7 of `semver-batch-workflow`).

## 0. Frame (a single round of questions)

Read the brief if provided, inspect the current folder (existing files, git, `.env`),
then ask **only what is missing**, all at once:

- GitHub repository name (default owner: the `gh` one), public or private;
- title and one-sentence description;
- stack / profile; containerized service published on release (`--docker`) or not;
- secrets needed in CI (keys present in `.env`);
- target date (defense, delivery) to date the batches;
- optional Forgejo mirror or other remote.

Defaults when the user does not say: public, `python-uv`, Python 3.12, author
"William Derue", the user's language for all content.

Prerequisites to check: `gh auth status` with the `repo`, `workflow`, `project` scopes
(otherwise have the user run `gh auth refresh -h github.com -s project`, with the `!`
prefix in Claude Code); a recent `uv` (`uv self update` if < 0.13); `jq`.

## 1. Bootstrap and GitHub repository

1. `git init -b main` if needed; minimal bootstrap commit **on main** (`.gitignore`,
   `LICENSE`, `.python-version`) — the only direct commit allowed, before protection.
2. `github-setup.sh -R <owner>/<repo> repo [--private] --description "<desc>"`
3. `github-setup.sh -R … labels`
4. `github-setup.sh -R … secrets <KEYS…>` (if CI secrets are needed).
5. `github-setup.sh -R … project "<Project title>"` → note the number (last line).

Private repository on a free plan: no branch protection, CodeQL or Dependency Review.
Say so, remove `ci-codeql` and the Dependency Review step, and do not run `protect`.

## 2. Tooling issue and branch

1. Issue `chore: repository tooling (CI/CD, templates, CodeGraph, Aikido, CodeQL)`
   (label `type:chore`).
2. Branch `chore/tooling` from main.
3. `scaffold.py --dest . --owner … --repo … --title "…" --description "…" --author "…"
   --profile python-uv [--docker] [--python 3.12] --project-number <N>`
4. Run the "Next steps" printed (lock, sync, format, lint, types, tests) and fix until
   green. With `--docker`: `docker build` then `curl /health` on the container.
5. Validate the workflows locally when possible: `actionlint` (with `shellcheck`
   installed, otherwise shell warnings only show up in CI) and
   `uvx zizmor --min-severity high .github/workflows`.
6. Complete `AGENTS.md` (brief context, providers, constraints) and `.env.example`
   (variable names, never values).
7. `codegraph init` (the `.codegraph/` index is ignored by git).
8. Commit `chore: repository tooling (…)` with `Closes #<issue>`, push, PR to main
   filling in the PR template (boxes "Maintenance", "No release", "Not applicable").

## 3. Gates, protection, merge

1. Wait for the checks: `gh pr checks <PR> --watch`. On failure, read
   `gh run view <id> --log-failed`, fix on the branch, push.
   Known failure: "Dependency review is not supported" → the dependency graph is not
   active yet; rerun `github-setup.sh repo` then the job.
2. All green → `github-setup.sh -R … protect` (required checks derived from the `ci-*` jobs).
3. `gh pr merge <PR> --squash`. Check that `release` ran and concluded "no release"
   (chore), and that the issue is closed.

## 4. Backlog and board

From the brief:

1. **Epics**: issues `epic: <functional area>` (label `type:epic`, no milestone,
   body: goal). 4 to 7 epics, functional and durable.
2. **User stories**: one issue per verifiable deliverable, following the fields of the
   matching template (feature: problem, solution, scope, checkable acceptance criteria,
   branch `<type>/<version>-<task>`; docs; chore). Brief requirements stated
   explicitly in the criteria.
3. **Batches**: `github-setup.sh -R … milestones v0.1.0=YYYY-MM-DD=<summary> …`, dates
   spread up to the target date; order patch → minor → major; dependencies respected
   (foundation first). Attach each user story to its milestone.
4. **Sub-issues**: attach each user story to its epic
   (`gh api -X POST repos/<repo>/issues/<epic>/sub_issues -F sub_issue_id=<REST id>`).
5. **Board**: add every issue to the Project (`gh project item-add`), Status
   "Planned" for user stories placed in a batch, "Backlog" otherwise, no Status for
   epics.
6. Record in the issues the **open points** that block (choices to make, missing keys)
   instead of inventing them.

## 5. Report to the user

Give: repository URL, board URL, gate results, list of batches and epics, then the
remaining **manual** actions (the API does not allow them):

- board views (Kanban grouped by Milestone, Current batch, Roadmap, Epics) and built-in
  workflows (Auto-add → Backlog, Item closed → Done, Item reopened → In progress) —
  details in §9 of `semver-batch-workflow`;
- connecting the repository to the Aikido GitHub app;
- `RELEASE_TOKEN` secret (fine-grained token with Contents + Workflows write): without
  it, tag creation fails (403) if workflows changed since the last release — which
  happens from the first Dependabot actions PR;
- Forgejo mirror if requested and not doable for lack of access.

Never display a secret value. Report honestly what failed or was not verified.
