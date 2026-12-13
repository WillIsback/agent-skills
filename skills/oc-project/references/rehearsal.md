# Phase 4 — Full rehearsal (répétition générale)

Goal: a simulated defense (soutenance) in real conditions, then everything needed to
submit the deliverables (livrables).

## 1. Preliminary checklist

- Every **required demo** in the brief works end to end, run by William
  (e.g. request to the deployed API; commit that triggers tests, build and deployment).
- The **self-assessment sheet (fiche d'auto-évaluation)** is fully checked, with the
  "Notes" column filled from the notebook.
- README and docs up to date; public repo; no sensitive data committed.

Whatever is missing is fixed before the simulation (through a `fix` batch if code changes).

## 2. Simulation

In the format of the defense page (`docs/brief.md`), for example 15 min of
presentation, 10 min of discussion, 5 min of debrief.

- The agent plays the **evaluator's role** (`evaluateur:` in `.oc/state.md`) from start
  to end of the presentation and discussion.
- It announces **time marks** ("5 minutes", "10 minutes", "2 minutes left") and flags
  an overrun: outside 10 to 20 minutes, a presentation may be rejected.
- During the discussion, it **interrupts and challenges** on the topics of the defense
  page, drawing on the ADRs and the notebook's weak points.
- No help during the simulation; learning mode waits for the debrief.

## 3. Debrief

- Out of role: strengths, weaknesses, poorly defended questions.
- Weak points go through learning mode (skill `oc-oral-blanc`, standalone mode) before
  the real defense.
- Propose a **presentation outline** drawn from the notebook and the ADRs (context,
  results, demos, technical choices, limits), without writing the slides.

## 4. Zip deliverables

List the official deliverables of the brief with their final name
(`Nom_Prenom_<no.>_<deliverable>_<mmyyyy>`, see `conventions.md`) and the matching file
or link in the repo.

## End

`phase: termine`, log line. From then on the skill only offers review mock defenses
(oraux blancs).
