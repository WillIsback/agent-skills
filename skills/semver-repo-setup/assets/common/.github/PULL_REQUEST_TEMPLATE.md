<!--
  Batch PR to main: Conventional Commits title, every issue of the batch referenced.
  Workflow: semver-batch-workflow skill (see AGENTS.md).
-->

# Pull Request

## Batch

- Batch branch: `<type>/<version>` (e.g. `fix/0.2.1`)
- Target version:

## Type of change

- [ ] Bug fix (`fix:`)
- [ ] New feature (`feat:`)
- [ ] Refactoring (`refactor:`)
- [ ] Documentation (`docs:`)
- [ ] Maintenance / tooling (`chore:`)
- [ ] Performance (`perf:`)
- [ ] Tests (`test:`)
- [ ] CI (`ci:`)
- [ ] Build / dependencies (`build:`)
- [ ] Revert a commit (`revert:`)
- [ ] **BREAKING CHANGE** (`<type>!:`)

## Batch issues

<!-- Required: one "Closes #..." line per issue in the batch. -->

- Closes #

## Expected semver impact

<!-- A mismatch with the title raises a (non-blocking) warning; the release computes the version from main's commits. -->

- [ ] **Patch** — `fix:` or `perf:` (x.y.Z)
- [ ] **Minor** — `feat:` (x.Y.z)
- [ ] **Major** — breaking change, `<type>!:` (X.y.z)
- [ ] **No release** — `docs:`, `chore:`, `refactor:`, `test:`, `ci:`, `build:`, `revert:`

## Evidence

```shell
__LOCAL_CHECKS__
```

## Preflight

<!-- Only if a release job is not covered by the PR CI. Otherwise: "Not applicable". -->

- [ ] Not applicable
- [ ] Replayed locally: <!-- what, result -->

## Checklist

- [ ] The PR title follows **Conventional Commits**
- [ ] Documentation (`README.md`, `CONTRIBUTING.md`, `docs/`) is up to date
- [ ] No secret, token or `.env` file committed
- [ ] No real network call in unit tests
- [ ] CI time does not grow without justification

## Notes for the reviewer

- Review scope:
- Risk points:
