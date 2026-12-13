---
name: semver-batch-workflow
description: William's Git/GitHub workflow (WillIsback) - typed epics and issues, GitHub Projects kanban board, semver version batches (patch -> minor -> major), batch branch plus one sub-branch per issue, a single PR to main, time-optimized CI gates, automatic release with bump. Use for planning, running and shipping a batch of work (issues, branches, board, PR, release) in one of his projects; for the initial setup of a repository, use semver-repo-setup.
---

# Semver version batch workflow

Working method by William Derue (GitHub: WillIsback). Tool-agnostic (Claude Code,
opencode, other agent). A full implementation lives in the repository's
`.github/workflows/`, `.github/ISSUE_TEMPLATE/` and `CONTRIBUTING.md`, as scaffolded by `semver-repo-setup`.

## 1. Issues

- One issue per change, created from a typed template: bug, feature, refactor,
  docs, chore/other.
- Each issue carries its semver impact: `fix`/`perf` -> patch, `feat` -> minor,
  breaking change (`!`) -> major; `docs`/`chore`/`test`/`ci`/`refactor` -> no release
  on its own.
- **Epic -> user story -> task** hierarchy via GitHub sub-issues:
  - epic = functional parent issue (label `type:epic`, no milestone), may
    span several batches;
  - user story = sub-issue of the epic; it is what goes into a batch and is
    worked on in a sub-branch;
  - task = sub-issue of the user story, or a checklist in its body if small.
- Issues are tracked in the repository's GitHub Project (see §9).

## 2. Version batches and processing order

- Work is grouped into **batches**; one batch = the next version.
- Strict order: **patch** batches (fix) first, then **minor** (feat), finally
  **major**.
- Batch branch: `<type>/<version>` (e.g. `fix/0.5.3`, `feat/0.6.0`, `major/1.0.0`).
- Each issue in the batch is handled separately on a sub-branch
  `<type>/<version>-<task>` (e.g. `fix/0.5.3-harden-paths`), created from the batch
  branch.
- The sub-branch is merged into the batch branch with a commit
  `<type>: merge <type>/<version>-<task> (#N)`.

## 3. Rules on main

- **Never merge directly into `main`.**
- A PR to `main` carries **the whole batch** (every issue of the batch branch).
- PR title and commits follow Conventional Commits
  (`feat`, `fix`, `refactor`, `docs`, `test`, `chore`, `perf`, `ci`, `build`, `revert`,
  `!` for breaking).
- The PR body references each issue (`Closes #N`) and ticks the declared bump
  (Patch / Minor / Major / No release).
- For an application shipped to users, **no merge until the open checks are cleared** on
  a batch alpha (see §4 bis).

## 4. Preflight

- Preflight is needed **only if** the PR CI does not cover a release job
  (impossible in PR CI, or too slow: full build, heavy CodeQL,
  tests on real hardware...).
- It then replays those missing jobs locally on the batch branch before opening
  the PR to `main`. If the PR CI covers everything, no preflight.

## 4 bis. Batch alpha and open checks (applications)

For a project that ships an application (desktop, mobile...), automated tests are not
enough: some checks need the real hardware, the real OS or real use. Before merging the
batch PR into `main`:

1. **Build a batch alpha** once all sub-branches are integrated, as the diagnostic
   variant when there is one (e.g. `devtools`: inspector, detailed logs, metrics
   bar): `gh workflow run build-devtools --ref <batch-branch> -f version=X.Y.Z-N`.
   **Numeric** pre-release suffix (`0.6.2-1`, not `0.6.2-alpha.1`): the Windows MSI
   installer rejects the others. Run artifacts only, nothing is published.
   Alphas are **never signed** (signing is reserved for the release: the build workflow
   refuses it once a feature is enabled), built **locally by preference**
   when the project provides alpha scripts (e.g. `scripts/build-alpha.sh` on Linux,
   `scripts/build-alpha.ps1` on Windows), with the `build-devtools` workflow as fallback.
2. **Write an "Open checks" section in the PR body**, with checkboxes:
   - one box per check, with the platform (🐧 Linux, 🪟 Windows, 🍎 macOS) and the
     **expected signal** (log line, diagnostic bar metric, visible
     behavior);
   - every issue of the batch that cannot be proven by an automated test;
   - checks still open from previous versions, testable on the available
     machines;
   - where to find traces (log paths per OS) and how to get the alpha.
3. **The human tests and ticks** (or dictates impressions to the agent, which ticks and
   opens one issue per problem found). An untestable check may be **explicitly
   deferred** (box text + reason), never silently skipped.
4. Merge only when every box is ticked or deferred. A blocking problem goes back
   to a batch sub-branch, then a new alpha (`X.Y.Z-N+1`).

Alpha and preflight run in parallel: preflight checks the code, the alpha the real experience.

## 4 ter. Retrospective and cleanup before each minor or major

Patch batches add code without ever removing any. Before opening a **minor** or
**major** batch, plan a cleanup task in that batch:

1. **Measure**: lines of code per category (code, tests, generated excluded), compared with
   the previous batch and the lowest known point; areas that grew the most; files
   over the project limit (e.g. 500 lines).
2. **Retrospective and code review** of those areas, also using the logs
   and decisions from the cycle's release tracking pages (§6 bis): dead code, duplicates,
   needless abstractions, leftovers from an original codebase (fork) never used, redundant
   tests. Tools:
   unused dependency and export analysis (`knip`, `cargo machete`, `cargo udeps`),
   code index (CodeGraph) for symbols without callers. Detailed method (measurement,
   false-positive triage, quantified stories, dry mode): skill `codebase-reduction`.
3. **Reduce**: one user story per area, in the batch, with a quantified target of lines
   removed and the "unchanged behavior" rule (existing tests stay green).
4. **Validate** with the batch alpha (§4 bis), with **exhaustive** tests when the cleanup
   touches user journeys.
5. Record the new total in the batch PR, to follow the trend from one version to
   the next.
6. **Publish the code map** when the repository has a CodeGraph index: regenerate, last
   in the batch PR and on a clean tree, the interactive codebase map (areas,
   lines, links between areas) shown in the documentation, with the upcoming version
   number. The generator is deterministic (same index = same file) and checkable
   (`--check`), so each minor or major map stays comparable with the previous one.

## 5. PR CI on main (blocking gates)

Usual categories (adapt to the language):

| Gate | Content |
|---|---|
| code-quality | formatting, lint, typing, actionlint, zizmor (workflow security), lockfiles |
| test | unit tests, coverage |
| security | Dependency Review, Gitleaks, Trivy, dependency scan, security exception registry with expiry |
| codeql | CodeQL `security-extended` on changed languages |
| traceability | issue referenced, valid PR type, declared semver bump consistent with the title |
| Aikido | analysis via the Aikido GitHub app |

All green -> merge -> release.

## 6. Release

- Triggered by the push to `main` (merge of the batch PR), or manually
  (`workflow_dispatch` with forced bump and dry-run).
- Bump computed from commits since the last `vX.Y.Z` tag: `!` -> major,
  `feat` -> minor, `fix`/`perf` -> patch, otherwise no release.
- Version consistency gate (the tag does not exist and is greater than the last one),
  then tag, GitHub Release and artifacts (packages, Docker image...).
- Serialized concurrency (`cancel-in-progress: false`).

## 6 bis. Tracking page after each release (applications)

The alpha checks (§4 bis) do not cover everything: the real update from the
previous version, use over several days, decisions left pending. After
each release of an application shipped to users, the agent opens an **interactive
tracking page** for the following period (until the next batch or the next deadline).
The agent replies and writes in the user's language.

- **Medium**: a shared, persistent page that the human fills in from any
  device and that the agent reads back (for example an Artifact page with a database; failing that
  a pinned issue with checkboxes, or a Project view). Content lives in the data, not in
  the page code: the same page serves as a template from one release to the next.
- **Three blocks**:
  1. **To check** - one row per item, states *To do / OK / Problem / Deferred* and a
     free note. It holds: the real update from the previous version; real use
     of the published version; checks cleared without testing on the alpha, to confirm when
     the chance comes; known backlog bugs to reproduce, candidates for the next
     patch; preparation of the next deadline.
  2. **Decisions** - each decision awaiting the human, with clickable options, the
     agent's recommendation flagged, and a free note.
  3. **Log** - dated findings: day, machine or platform, importance (blocking, annoying,
     minor, idea), one line of text.
- **Size proportional to the release**: a large minor raises many items, a patch
  a few. Do not pad the list.
- **Review** when the human asks: the agent reads the data, opens one issue per
  blocking or annoying problem or finding, puts candidates in the next batch and applies
  the decisions. A decision ticked on the page counts as the human's instruction; an
  irreversible action (merge, publication) is still confirmed in the conversation.
- **Closing**: ticking the real-update box closes the published batch. Findings
  feed the composition of the next batch and the retrospective before a minor (§4 ter).
- **Privacy**: no real user data (content, documents, private screenshots)
  in the page or in the issues that come out of it.

## 7. CI/CD time optimization (standing principle)

Workflow run time drives efficiency. Always:

- **Never build the same artifact twice**: build once, pass the
  artifact between jobs (`upload-artifact`/`download-artifact`, image pushed once
  then promoted by tag rather than rebuilt).
- **Cache systematically**: dependencies (uv/pip/pnpm/cargo cache), Docker layers
  (`cache-from/cache-to: type=gha`), models and heavy data, precomputed indexes.
- **Filter by paths**: run a gate only if the relevant files change
  (`paths`/`dorny/paths-filter`), with an always-present "required" job for
  branch protection.
- **Parallelize** independent gates; `concurrency` + `cancel-in-progress: true`
  on PRs.
- **Move heavy work out of PRs** (full CodeQL, multi-platform build, long tests):
  release, weekly schedule, or local preflight.
- `timeout-minutes` on every job; pin actions by SHA.
- Measure: watch run durations and treat any drift as a `ci` issue.

## 8. Standard repository tooling

Automated setup: skill `semver-repo-setup` (scaffold + GitHub settings + board + backlog).

- **CodeGraph**: `.codegraph/` index (`codegraph init`), MCP server declared in
  `.mcp.json`, codegraph tool permissions in the agent config.
- **Aikido**: GitHub app connected to the repository, `.aikido` folder, scans via MCP.
- **CodeQL**: `ci-codeql` workflow (PR: changed languages; heavy: weekly/release).
- **Diagnostic alpha** (applications): on-demand `build-devtools` workflow
  (`workflow_dispatch`, version as input, short-lived artifacts), and an "Open
  checks" section in the PR template (§4 bis).
- **GitHub**: issue and PR templates, Project, `main` protection (PR required,
  required gates), grouped Dependabot. Auto-merge only for minor/patch groups, once
  **all** checks are finished and green; an isolated PR (major, or 0.x -> 0.y) is reviewed
  by hand. Families that must move together (SDK, `windows`/`windows-core`...) have
  their own group; pinned dependencies or ones not compiled in CI are ignored.
- **Parallel agents on one machine**: `AGENTS.md` requires targeted tests
  during development (`vitest related --run <files>`, `cargo test -p <crate>`),
  the full suite only once before the final commit. The repository caps test workers
  (vitest `maxWorkers`), and the Rust dev profile skips the incremental cache
  when several worktrees share a `target/`. Each sub-agent's brief repeats this.
- Docs: `CONTRIBUTING.md` (flow, gates, local checks) and `AGENTS.md`
  pointing to this workflow.

## 9. Kanban board (GitHub Projects)

One Project per repository, linked to it. Columns = **Status** field:

| Status | Meaning | Moved by |
|---|---|---|
| Backlog | issue created, no milestone | "Auto-add" workflow |
| Planned | attached to a milestone (= batch) | the agent/human when setting the milestone |
| In progress | sub-branch `<type>/<version>-<task>` open | the agent when starting the task |
| In batch | sub-branch merged into the batch branch | the agent after the merge |
| Done | batch PR merged into main, issue closed | "Item closed" workflow |

- **`Closes #N` only closes the issue on merge into the default branch**: a
  sub-branch merged into the batch leaves the issue open (by design). The
  "In batch" column cannot be automated by built-in workflows: the agent
  updates it with `gh project item-edit`.
- Milestones = batches, **with a due date** (Roadmap view). Sorting by milestone
  follows semver order, hence the patch -> minor -> major rule (`v0.1.1` < `v0.2.0`).
- **Open** epics have no Status (off the kanban); their progress shows via "Sub-issues progress".
  A **closed** epic moves to **Done** ("Item closed" workflow): never remove the
  status of a closed epic, or it shows up under "No Status".
- Views (create them in the UI, the API does not handle views):
  1. **Kanban**: Board, Status columns, Group by Milestone, filter `-label:type:epic`.
  2. **Current batch**: Board filtered `milestone:<batch> -label:type:epic`, limit 2 on "In progress".
  3. **Roadmap**: Roadmap on Milestone dates, Group by Parent issue.
  4. **Epics**: Table `label:type:epic` with the Sub-issues progress column.
- Built-in workflows: Auto-add (-> Backlog), Item closed (-> Done), Item reopened (-> In progress).

Useful commands for the agent:

```bash
# identifiers
gh project view <N> --owner <owner> --format json --jq .id
gh project field-list <N> --owner <owner> --format json \
  --jq '.fields[]|select(.name=="Status")'
gh project item-list <N> --owner <owner> --format json --limit 200
# move a card
gh project item-edit --project-id <PID> --id <ITEM_ID> \
  --field-id <STATUS_FIELD_ID> --single-select-option-id <OPTION_ID>
# attach a user story to an epic (REST id of the child issue, not its number)
gh api -X POST repos/<owner>/<repo>/issues/<epic>/sub_issues \
  -F sub_issue_id=$(gh api repos/<owner>/<repo>/issues/<n> --jq .id)
```

The `project` scope is required: `gh auth refresh -h github.com -s project`.
