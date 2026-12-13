---
name: product-roadmap
description: William's method (WillIsback) to build a product's annual roadmap driven by its value, not by a feature list - current state from the repositories (issues, PRs, releases, docs, project memory), a single value metric compared with controls and numeric goals to validate, five themes, a value section detailed per component (application and technical component), the owner's epics, a release cadence of 5 to 10 days in few substantial batches (one theme per minor) with code size control (CodeGraph, line budget), a dated patch / minor / major version plan with milestones and criteria, the questions to the owner before freezing, and as main deliverable an interactive timeline (one row per theme, release track by version type, filters, details on click). Use to define, resume or revise a quarterly or annual roadmap. Combines with beta-metrics (the metric), semver-batch-workflow (the batches) and agent-team.
---

# Value-driven product roadmap

Method by William Derue (GitHub: WillIsback) to build a product's annual roadmap,
whatever the domain. The timeline starts from the template `assets/timeline.html`
(fictional example data).

Two deliverables, in this order of importance:

1. **The interactive timeline**: the roadmap reads at a glance. It is what the
   owner looks at; a long document reads poorly.
2. **The reference document**: the details (findings, goals, levers, epics,
   questions), for whoever wants to dig. It feeds the timeline, it does not replace it.

Reply to the user and write both deliverables, timeline labels included, in the user's language.
Nothing is frozen before the owner's answers (§9).

## 1. Current state

Start from what exists, never from a blank page. Read, in each repository of the product:

- releases and tags (date, actual cadence, latest version), `CHANGELOG` or Versions page;
- open PRs, epics and open issues, milestones (often missing: note it);
- public documentation: known limits, published measurements, product principles;
- decisions left to the owner in cleanup PRs;
- project memory and previous deliverables (deck, notes).

Output: a table of past releases (date · version · what changed), the list
of work in progress, and the published limits. Every number is checked in the repository.

## 2. Compass: a single value metric

The roadmap serves the product's promise, measured by **an observable behavior**, not
by usage or technical traces (to find it: skill `beta-metrics`).

- Measure before / after the intervention, normalized by volume (e.g. errors per 1,000 actions).
- Always compared with **controls** (items not yet worked on for the same
  person, ideally randomly drawn): without a control, a drop proves nothing.
- A goals table: goal · measure · proposed target · deadline. Targets are
  **proposals to validate**, to confirm after the first review.
- The product's non-negotiable constraints (e.g. "no forced step in the main action")
  are written as constraints, not as goals.

## 3. Themes

Five themes at most, each with its "why" and its planned content. The first ones
carry the compass (prove the effect, extend the value); the next ones make it
possible or widen it (distribution, reliability and version 1.0, tooling and hygiene).
An "Out of roadmap" line says what will not be done, and why.

## 4. Value section, component by component

A full section on what creates the product's value (its domain side):

- **What is in place**: mechanism · principle · for which cases.
- **Levers in the application**: lever · what changes for the user · how we
  judge it works · quarter.
- **Levers in the technical component** (engine, API, model): what it provides · what
  the application gets from it · quarter. Look for the lever that unlocks the others (often:
  the component reports successes, not only errors).
- **Uncommitted leads**.
- **Decision rule**: a lever is kept only if it does better than the controls.

## 5. Owner's epics

The owner adds their epics (distribution, enterprise deployment, integrations).
For each: what the user gets · points to handle (technical, security, privacy,
documentation) · success measure · quarter. If their list looks incomplete
(empty bullet), say so and ask for the rest.

## 6. Cadence and code hygiene

- **A release at least every 5 to 10 days**, but **few, substantial batches**: a minor
  ships one whole user-facing theme (an epic or a coherent set of stories, typically one
  to two weeks of work, its cleanup task included), never one feature per minor. Patches
  fill the cadence between minors (fixes, alpha reservations, measurement reports); if
  nothing is ready by day 10, publish a fix batch. CI gates do not move
  (`semver-batch-workflow`).
- **Size check**: several minors on the same day, or a minor with a single story, means
  the batches are too small; merge adjacent milestones of the same theme. When the actual
  pace (release history) beats the plan, regroup the batches rather than multiply them.
- **Uncalled code**: a CodeGraph pass every batch (symbols with no caller), completed
  by `knip` or `cargo machete`; every listed item is removed or justified in the PR.
  Deprecated code carries its removal version.
- **Code size**: agent-driven development produces too much. Table per zone (current
  lines · end-of-year target), domain data counted apart, no cap on tests.
  Each PR shows the delta per zone; every minor batch carries its cleanup task; files
  under the project's limit; the agent rereads its diff to shorten it before review.

## 7. Version plan and milestones

- List **every release of the year**: date · version · theme · what it ships. Semver
  order respected; usually a single major planned (1.0, behind its milestone).
- **Check the cadence with a script** before publishing: no gap above 10 days,
  including from the end of the previous year and up to the end of the year; count the
  minors and check that each one ships a theme, not a single story.
- **Workstreams**: theme · name · start · end · version that ships it (or none, if it runs
  without its own release, like a measurement campaign or a permanent hygiene rule).
- End-of-quarter **milestones**, each with a verifiable criterion (e.g. "gap of at least
  30 points with the controls") and what happens if it is not met.

## 8. The interactive timeline

Start from `assets/timeline.html` and replace its data (arrays `TH`, `R`, `C`, `G`,
`Q`, commented at the top of the script) as well as the title and intro.

- **Title = the finding** (e.g. "40 releases, one every 5 to 10 days, and 1.0 in
  September"), key numbers below (releases, minor, patch, major, longest gap).
- **One row per theme**, own color; each workstream is a bar under its name, which
  ends on the release that ships it, version next to the name; dashed if no release.
  Labels are never truncated: workstreams spread over sub-rows by label width.
- **Release track**: dot = patch, circle = minor, diamond = major.
- **Quarters** as alternating bands, **milestones** as black diamonds with a dashed line.
- **Interactions**: filters by theme and by version type, hover = summary, click on a
  release, workstream or milestone = detail panel (date, gap with the previous one,
  workstreams shipped).
- Readable in light and dark, clean horizontal scrolling on phones.
- Check the rendering (wide, dark, narrow screenshots) before publishing; publish as
  an artifact and give the link. Keep a copy of the source in the project files.

## 9. Questions before freezing

- A **decision card** for the one trade-off that changes the course (e.g. "which focus in
  the first quarter?"), with a recommended option.
- The other questions as a checklist in the document: available time, external
  deadlines, number of testers, priority entry points, date and condition for 1.0,
  realism of the targets, business model.
- Each answer is carried over into the document, the timeline and the project memory.

## Deliverables

- Interactive timeline published (artifact) and its source.
- Reference document (findings, compass, themes, value section, epics, cadence and
  hygiene, quarters, out of roadmap, questions).
- Owner's decisions recorded in the project memory.
- Then, batches ship with `semver-batch-workflow`.
