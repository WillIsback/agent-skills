# Contributing

## Workflow

The repo follows the "semver version batches" workflow
([`semver-batch-workflow` skill](https://github.com/WillIsback/agent-skills)):

1. One **issue** per change (templates: bug, feature, refactor, docs, chore); epics
   group user stories as sub-issues.
2. Issues are grouped into **batches** (milestones), one batch = the next version,
   handled in the order **patch → minor → major**.
3. Batch branch `<type>/<version>` (e.g. `feat/0.2.0`) created from `main`.
4. Each issue on a sub-branch `<type>/<version>-<task>`, merged into the batch branch
   with `<type>: merge <type>/<version>-<task> (#N)`.
5. Batch complete (and preflight if needed) → **one PR to `main`** following the
   [PR template](.github/PULL_REQUEST_TEMPLATE.md). Never merge directly on `main`.
6. Gates green → merge → automatic release with the right bump.

PR title and commits in **Conventional Commits** format. Only `feat` (minor),
`fix`/`perf` (patch) and `!` (major) trigger a release.

## Board

https://github.com/users/__OWNER__/projects/__PROJECT_NUMBER__ — columns Backlog → Planned →
In progress → In batch → Done. `Closes #N` closes the issue only when the batch merges into `main`.

## CI gates (PR to `main`)

Each gate runs only if its files change (a skipped job counts as passed for branch
protection).

| Workflow | Checks |
|---|---|
__GATES_ROWS__
| `ci-security` | Dependency Review (licenses), exceptions registry, Trivy, Gitleaks |
| `ci-traceability` | referenced issue, PR type, semver consistency |
| Aikido | Aikido GitHub app (SAST, secrets, dependencies) |

## Release (push to `main`)

| Step | Role |
|---|---|
| `detect` | semver bump from the commits since the last tag |
| `gate-version-consistency` | tag does not exist and is higher than the previous one |
<!-- >>> docker -->
| `image` | Docker image built **once**, scanned (Trivy), pushed to GHCR, attested |
<!-- <<< docker -->
| `publish` | `vX.Y.Z` tag + GitHub Release (changelog) |

Lint, tests, CodeQL and SCA are not replayed: they ran on the batch PR.

### Preflight

Needed only if a release job is not covered by the PR CI.

## Local checks

```bash
__LOCAL_CHECKS__
```

## Secrets

- Local: `.env` (never committed, template `.env.example`).
- CI: repo secrets; optional `RELEASE_TOKEN` (fine-grained token with Contents +
  Workflows write, see `release.yml`).

## Security exceptions

A temporarily accepted alert goes into `.github/security-exceptions.yml`
(justification, author, expiry date) and is copied into `.trivyignore`. An expired
exception fails the CI.
