# Phase 3 — Batch-by-batch delivery (livraison)

Goal: deliver the project batch by batch following the `semver-batch-workflow` skill
(batch branch, sub-branches per user story, one PR into `main`, automatic release),
without ever merging a batch William cannot defend.

## Batch loop

1. **Announce the batch** (`lot:` in `.oc/state.md`, board milestone): user stories,
   targeted indicators of the self-assessment sheet (fiche d'auto-évaluation), 👤 parts
   of each.
2. **🤖 parts**: the agent codes, tests and documents, sub-branch by sub-branch,
   following `semver-batch-workflow` (and TDD when there is code).
3. **👤 parts**: the agent **does not do them**. It prepares the ground, explains the
   concepts, guides step by step and reviews what William produces. Examples: choose
   the critical test cases, set an alert threshold, run `docker build` then `docker run`
   yourself, interpret a report, write a validation rule. An unfinished 👤 part blocks
   the batch.
4. **Batch PR into `main`**: CI green, PR body following the repo template. William
   reviews the diff.
5. **Mock defense (oral blanc)**: invoke the `oc-oral-blanc` skill on the PR (gate id
   `v<X.Y.Z>`). It writes the batch entry into `.oc/carnet.md` and, if everything is
   mastered, the `oc-gate` line.
6. **Merge** only when William asks.

## Gate rule (with or without the hook)

**Never run `gh pr merge` on a batch PR without an
`oc-gate: v<X.Y.Z> validé <date> sha:<7 chars>` line in `.oc/carnet.md` whose SHA is
the PR's current head** (`gh pr view <n> --json headRefOid`). If a commit was pushed
after the oral, run the "delta" oral of `oc-oral-blanc` (at least one question on what
changed) before any new `oc-gate` line. Never `--auto`, never merge through `gh api`,
and a gate denial is never worked around. The `oc-merge-gate.sh` hook enforces it
under Claude Code; elsewhere, the rule stays the same.

## After the merge

- Check that the release came out (`gh release list`, and the published artifact:
  image, Pages, package); report any failure rather than hide it.
- `.oc/state.md`: `lot:` = next batch on the board, log line.
- Copy the notebook's "Notes for the sheet" into the self-assessment sheet if William
  keeps it up to date as he goes.

## End of phase

When the last batch is merged and every indicator of the objectives matrix is
covered: `phase: repetition`, then `references/rehearsal.md`.
