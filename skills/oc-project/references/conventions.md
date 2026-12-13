# OC project conventions

## Naming and layout

- GitHub repo: `OC-{AIE|DIA}-P{n}-{Nom}`, owner `WillIsback`, public.
  `{Nom}` = official project title in the track (parcours) (`track-catalog.md`), words
  separated by hyphens, no accents or punctuation. Example:
  `OC-AIE-P8-Confirmez-vos-competences-en-MLOps-Partie-2`.
  Project split over several repos: suffix (`-Livrable`, `-Backend`, `-Phase1`, `-Training`).
- Local folder: `/home/will/formation_OC/ai_engineer/P{n}_<title>/` (AIE) or
  `/home/will/formation_OC/dev_fullstack_ai/P{n}_<title>/` (DIA).

## OC-specific folders (never versioned)

Add to the project's `.gitignore`:

```
.oc/
exercices/
```

| Path | Content |
|---|---|
| `.oc/sources/` | PDFs provided by OC: `mission.pdf`, `livrables-soutenance.pdf`, `fiche-auto-evaluation.pdf` |
| `.oc/state.md` | project state (template `assets/state.md`) |
| `.oc/carnet.md` | defense (soutenance) notebook (template `assets/carnet.md`) |
| `.oc/handoff-cadrage.md` | handoff note for framing done outside the skill (optional) |
| `exercices/` | learning-mode exercise drafts |

**PDF only.** HTML exports of OC pages are empty shells (content rendered in
JavaScript) and contain personal data (email, phone): refuse them and explain why.
OC content is never copied as is into the repo: `docs/brief.md` rephrases it.

## 👤 / 🤖 split

- **👤 Your part**: what William does himself — decide, interpret, justify, and do by
  hand at least once (`docker build`, choose test cases, set a threshold, read a report).
- **🤖 Delegated**: what the agent produces — code, boilerplate, scripts, configuration,
  first drafts of docs.
- Rule: any self-assessment sheet (fiche d'auto-évaluation) indicator phrased "I can
  justify / interpret", "I defined" or "I documented the strategy" has a non-empty 👤 part.

## Gate line

Written by `oc-oral-blanc` into `.oc/carnet.md`, read by the `oc-merge-gate.sh` hook
(exact format, keep the French `validé`; the `.oc/` file names above are read as is):

```
<!-- oc-gate: <id> validé <YYYY-MM-DD> sha:<first 7 characters of the head SHA> -->
```

`<id>` = `v<X.Y.Z>` for a batch PR (`<type>/X.Y.Z` into `main`, whatever the type), `specs`
for the specs PR (`docs/X.Y.Z-specs`). The last line for an `<id>` wins; a commit
pushed after validation invalidates it ("delta" oral of `oc-oral-blanc`).
Exempt: the tooling branch, `dependabot/*` and any branch that is not a batch.
Always denied in an OC project: merging through `gh api`, `gh pr merge --auto`, several
merges in one command. A gate denial is never worked around.

## Quality and security

No SonarCloud: static analysis and security go through Aikido and CodeQL, already
provided by `semver-repo-setup`.

## Zip deliverables

OC naming: folder `Titre_du_projet_nom_prenom`, files
`Nom_Prenom_<no.>_<deliverable_name>_<mmyyyy>` (mmyyyy = month and year the project
**started**). Example: `Derue_William_1_historique_122026`.
