# AGENTS.md — __TITLE__

__DESCRIPTION__

<!-- Project context (specification, providers, constraints): to complete. -->

## Workflow (mandatory)

Skills `semver-batch-workflow` and `semver-repo-setup`
(https://github.com/WillIsback/agent-skills). Summary:

- One typed issue per change (`.github/ISSUE_TEMPLATE`); epics = `type:epic` parent
  issues, user stories = sub-issues.
- Version batches (dated milestones) handled in the order **patch → minor → major**.
- Batch branch `<type>/<version>`; one sub-branch per issue `<type>/<version>-<task>`,
  merged into the batch branch with `<type>: merge <type>/<version>-<task> (#N)`.
- **Never commit or merge directly on `main`**: one PR per batch, with `Closes #N`
  for each issue.
- Board: https://github.com/users/__OWNER__/projects/__PROJECT_NUMBER__ — keep the
  Status column up to date (In progress, In batch) with `gh project item-edit`.
- Conventional Commits; `feat` → minor, `fix`/`perf` → patch, `!` → major.
- Preflight only if the PR CI does not cover a release job.
- Always minimize CI/CD time: never build twice, cache, filter by paths, keep heavy
  work out of PRs.

## Commands

```bash
__DEV_COMMANDS__
```

## Conventions

- Unit tests never hit the network: mock it. Real tests are marked `integration`.
- Explore the code with CodeGraph (`codegraph_explore`) before grep/reading.
- Write texts, docs, commits and PRs in the project language chosen at setup.
