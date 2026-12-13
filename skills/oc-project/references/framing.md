# Phase 1 — Framing (cadrage)

Goal: understand the project, what already exists and what the evaluator will grade, then
create a repository where every user story is linked to the self-assessment sheet (fiche
d'auto-évaluation), with William's share (👤) and the delegated share (🤖).

Show the result of each step to William and have him correct it before moving to the
next. One question at a time.

## 0. Resume mode (always first)

Inventory what already exists:

- `.oc/sources/` (PDF), `.oc/handoff-cadrage.md` (framing done outside the skill);
- `docs/brief.md`, objectives matrix;
- GitHub repo `OC-{AIE|DIA}-P{n}-…` (`gh repo view`), Project, issues, milestones.

For each step below already covered: **pre-fill** it from these artifacts, present it
for validation instead of redoing it, and run only what is missing. Create
`.oc/state.md` (template `assets/state.md`) right away, with `phase: cadrage`.

## 1. Sources

- Ask for the three PDFs if missing: **mission page**, **"Deliverables and defense"
  page (Livrables et soutenance)**, **self-assessment sheet** (printed to PDF from the
  platform).
- Copy them into `.oc/sources/` as `mission.pdf`, `livrables-soutenance.pdf`,
  `fiche-auto-evaluation.pdf`.
- **Refuse HTML exports** and say why: their content is rendered in JavaScript (no
  useful text in the file) and they contain personal data.
- Read the PDFs (PDF reading tool, otherwise `pdftotext -layout`).

## 2. Brief

Produce `docs/brief.md` from `assets/brief.md`: scenario, official deliverables, steps,
defense (target date from `track-catalog.md`, evaluator's role, format, **required
demos**, **discussion topics**), zip naming. Rephrase, do not copy.

Fill in `.oc/state.md`: `parcours`, `projet`, `soutenance`, and `evaluateur`
(role played by the evaluator according to the defense page, e.g. "Chloé Dubois, Lead
Data Scientist").

## 3. Study of what exists

- Find in `track-catalog.md` and `formation_OC/` the projects this one depends on
  (brief: "reuse the model from project …") and those whose standards are reusable.
- Read their README, `docs/`, artifacts (models, databases, CI workflows).
- Report: what is reusable, what is missing, and above all the **traps that change the
  project** — a constraint, an inconsistency or a shortcut William may not have
  seen (e.g. a model that expects computed features while the brief talks about raw
  customer data; a test set without a target, which prevents tracking real
  performance). Complete the "Reused existing work" section of the brief.

## 4. Objectives and split

- Fill the matrix `assets/objectives.md`: one row per sheet indicator, linked to a
  deliverable and to a user story to create.
- For each user story: `👤 Your part` and `🤖 Delegated` according to
  `conventions.md` (any "justify / interpret / defined" indicator ⇒ non-empty 👤).
- Have **William validate the matrix before creating the repository**; insert it into
  the brief.

## 5. Repository and kanban

**Before any `git init` or commit**, write the lines `.oc/` and `exercices/` into the
folder's `.gitignore`, then check with `git check-ignore .oc/x exercices/x` once the
repository is initialized: the folder already holds the OC PDFs and the handoff note,
and the bootstrap commit of `semver-repo-setup` must never include them. Tell
`semver-repo-setup` that this `.gitignore` exists and must be kept.

Invoke the `semver-repo-setup` skill with this brief:

- name `OC-{AIE|DIA}-P{n}-{Nom}` (`conventions.md`), public, one-sentence description;
- stack inferred from the existing work (profile, and `--docker` if a service ships);
- target date = defense date, to date the batches;
- backlog: epics per domain, one user story per verifiable deliverable; in each user
  story, a **`Sheet:`** section listing the covered indicators (repeated in the
  acceptance criteria) and a **`👤 Your part` / `🤖 Delegated`** section.

OC-specific additions, in the tooling branch:

- check that `.oc/` and `exercices/` are still in the final `.gitignore` (the stack
  profile may have rewritten it);
- initialize `.oc/carnet.md` from `assets/carnet.md` (local, not versioned).

## End of phase

Summarize (repo and board URLs, dated batches, traps kept), add a line to the
`.oc/state.md` log and set `phase: specs`. Continue with `references/specs.md`.
