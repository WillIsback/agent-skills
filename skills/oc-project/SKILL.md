---
name: oc-project
description: Orchestration of William's (WillIsback) OpenClassrooms projects, AI Engineer (AIE) or AI Developer (DIA) track - framing from the project PDFs (mission, deliverables and defense, self-assessment sheet), repository and kanban, specs session with ADRs and Mermaid diagrams, batch-by-batch delivery with a mandatory mock defense (oral blanc) before each merge, full defense (soutenance) rehearsal. Use as soon as an "OC" or "OpenClassrooms" project comes up, for a formation_OC/ folder, or to resume an OC project in progress.
---

# OpenClassrooms project

An OC project is validated at a defense (soutenance) where the evaluator, in a scenario
role, grades the deliverables (livrables) with the self-assessment sheet (fiche
d'auto-évaluation). This skill takes William there with a clean repository **and** the
ability to defend every committed line. The AI codes; William decides and justifies.

## 1. Locate the project

1. Infer track (parcours) and number from the current folder:
   `formation_OC/ai_engineer/P<n>_…` → AIE, `formation_OC/dev_fullstack_ai/P<n>_…` → DIA.
   Otherwise, ask.
2. Read `.oc/state.md` (format: `assets/state.md`).
   - Missing and empty folder → phase `cadrage`.
   - Missing but artifacts present (sources, `docs/brief.md`, GitHub repo, note
     `.oc/handoff-cadrage.md`) → phase `cadrage` in **resume mode** (see
     `references/framing.md`).
   - Present → resume the phase it names.
3. Announce in one line: project, phase, next action.

## 2. Phases

| Phase | Reference to load | Output |
|---|---|---|
| `cadrage` (framing) | `references/framing.md` | brief, objectives matrix, repo + kanban |
| `specs` | `references/specs.md` | `docs/spec.md` (ADR), `docs/architecture.md` (Mermaid) |
| `livraison` (delivery) | `references/delivery.md` | one batch per PR, each validated by a mock defense |
| `repetition` (rehearsal) | `references/rehearsal.md` | simulated defense, list of zip deliverables |
| `termine` (done) | — | nothing to do; offer a review mock defense |

Phase names are values stored in `.oc/state.md`: keep them. Load only the current
phase's reference. Shared conventions (naming, `.oc/`, 👤/🤖, gate line):
`references/conventions.md`. Projects and dates: `references/track-catalog.md`.

## 3. Cross-cutting rules

- Reply and write in the user's language. One question at a time; a recommendation
  rather than a menu.
- **👤 is never done in William's place**: the agent prepares, explains, guides,
  reviews. 🤖 is done by the agent.
- **Never `gh pr merge` on a batch or specs PR without a valid `oc-gate` line for the
  head SHA** in `.oc/carnet.md` (skill `oc-oral-blanc`). The `oc-merge-gate.sh` hook
  enforces it under Claude Code; without the hook, the rule still applies.
  Merge only when William asks. A gate denial is never worked around (`gh api`,
  `--auto`, another form): it is lifted only by a validated mock defense.
- Update `.oc/state.md` (phase, batch, log) at each transition.
- Never version `.oc/` or `exercices/`, never publish the content of OC PDFs.

## 4. Delegated skills

- `semver-repo-setup`: repo creation, CI/CD tooling, board and backlog (end of framing).
- `semver-batch-workflow`: batches, branches, PRs, releases (delivery).
- `oc-oral-blanc`: mock defense and understanding gate (end of each batch and of specs).
