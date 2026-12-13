# Phase 2 — Specs session

Goal: make, with William, every structural decision of the system, making him
understand the context and consequences of each. Each decision becomes an ADR and a
likely defense (soutenance) question.

## Flow

1. **List the decisions** to make, from the brief, the existing work and the backlog
   (API contract, storage, tools, deployment, monitoring, optimization…). **Order them
   by dependency**: what constrains the others first (the input contract before
   validation, storage before drift analysis). Show the list.
2. **One decision at a time**, in ADR format (`assets/spec.md`):
   - **Context**: what the brief, the existing work and the constraints impose;
   - **Options** (2 or 3), described concretely, with their trade-offs;
   - **Recommendation** from the agent, with its reason;
   - **Choice** by William — wait for his answer before going further;
   - **Consequences** for the code, the tests, monitoring and the defense;
   - **Sheet indicators** concerned;
   - **Likely oral question** ("Why X rather than Y?").
   If William hesitates or misses a consequence, explain it before he decides:
   a decision he cannot justify must not be made in his place.
3. **Backlog**: if a decision adds, splits or re-dates user stories, update the issues
   and the board, and say so.

## Deliverables

- `docs/spec.md`: overview, then one ADR per decision.
- `docs/architecture.md` (`assets/architecture.md`): **Mermaid** diagrams, at least
  **components**, **sequence** of the main flow and **deployment** (from push to the
  target environment). A class diagram only if the code has a real domain model.

## Commit and gate

- Branch `docs/<X.Y.Z>-specs` (X.Y.Z = version of the first batch), `docs:` commit, PR
  into `main` following `semver-batch-workflow` (no release).
- Before merging: skill `oc-oral-blanc` on this PR, gate id **`specs`**.
  No `gh pr merge` without the line `oc-gate: specs validé …` for the head SHA.

## End of phase

William approves `docs/spec.md` and `docs/architecture.md`, the PR is merged. Log in
`.oc/state.md`, then `phase: livraison` and `lot:` = first batch on the board. Continue
with `references/delivery.md`.
