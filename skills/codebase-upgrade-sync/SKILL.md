---
name: codebase-upgrade-sync
description: Upgrade synchronization between two related codebases (William's method, WillIsback) - cross-watch that never scans or compares everything. Init (or reset) with the user - they describe in plain words the building blocks to keep in sync, the agent restates them and investigates narrowly by paths and keywords; otherwise a bounded global scan proposes candidate blocks. Then silent watch of the chosen scope only, triggered by each release - backend diffs, screenshots and visual comparison of equivalent screens, quality and security CI aligned on the better of the two, shared open issues, comparative study when one block is built differently on each side. Only suggestions are published (fix to port, version bump, contract drift, shared problem, missing check), dated, numbered and versioned in an artifact both projects can read. Use for "init", "reset", a watch pass, or when asked what one codebase should take from the other.
---

# Upgrade synchronization between two codebases

Method by William Derue (GitHub: WillIsback) so that two related codebases benefit from
each other: a fix, a dependency bump or a screen improvement made on one side is spotted
and proposed to the other. The repositories are called **A** and **B**.

Principle: **never scan or compare everything**. Only the scope chosen at init is read;
the watch is silent; only suggestions come out, in the register.

## Vocabulary and files

- **Block**: a feature shared by both codebases (e.g. "API HTTP client", "settings
  screen"). It has a name, a type (`backend`, `frontend` or `tooling`), paths and keywords
  **in each repository**, and for the frontend the list of equivalent screens. A `tooling`
  block (CI, quality checks, security, dependencies) aims at **alignment**: same stack and
  same checks on both sides, at the level of the better of the two.
- **Structural divergence**: one block solved differently on each side (another language,
  layer or library). Status: `to study`, `accepted` (reason), or `converge` (number of the
  suggestion that carries it).
- **Scope**: the list of blocks and divergences, in `scope.yml` (template
  `assets/scope.yml`), with the **cursors**: last release or commit seen in A and in B.
- **Register**: suggestions and shared problems, published as an artifact (page, shared
  document or file in a third repository) that both projects can read.

`scope.yml` and the register source live together, outside both watched repositories
(files of a shared project or a third repository), so that neither of them owns them.

## 1. Init (or reset)

Triggered by "init", "reset" or a missing `scope.yml`. Reset starts over on the scope and
cursors but **keeps the register** (its history is the record).

1. **Frame**: URL and tracked branch of A and B, register location, pass trigger
   (recommended: each release of A or B; otherwise a fixed rhythm). Ask, do not guess.
2. **Key question**: "Do you already know which blocks you want to keep in sync?"
   - **Yes**: the user describes them in their own words. The agent **restates** each
     block (name, type, what it does), then **investigates narrowly**: `git ls-files` and
     `git grep -l -i` on the given keywords, reading only the files found, in A then in B.
     For each block it proposes paths and keywords on each side, with what it found
     ("HTTP client: `src/api/` in A, `app/net/client.ts` in B"), and reports a block it
     cannot find on one side instead of making it up. A block solved differently on each
     side is recorded as a structural divergence `to study`.
   - **No**: **bounded global scan**, without reading the code: directory tree two or three
     levels deep, manifests (shared dependencies and their versions), module, route and
     screen names, configuration files. Output at most ten candidate blocks ranked by
     overlap, and let the user choose.
3. **Frontend**: for each screen block, list the equivalent screens (route or navigation
   path, starting state, window size) and how to launch each application for capture.
4. **Validation**: show the scope as a table (block · type · A · B · keywords); the user
   corrects it; write `scope.yml` with cursors at the latest release (or head commit) of
   each tracked branch. No suggestion at init, except for a `tooling` block: the gap
   table (check · A · B · state of the art) becomes the first suggestions, since the
   initial gap is exactly what must be closed.

## 2. Watch (silent)

On each pass, on the scope only:

1. **Filter**: `git fetch --tags`. When triggered by a release, compare its tag with the
   previous one: `git diff -M --name-status <prev-tag>..<tag>`, intersected with the
   scope paths. No scope file touched: move the cursor, nothing else. Otherwise the
   investigation covers only the scope files changed in the release, plus
   `git log -i --grep=<keyword> <prev-tag>..<tag>` (commits that mention them elsewhere).
   With a fixed rhythm, same thing between the cursor and the branch head. A scope file
   renamed or moved: fix its path in `scope.yml` if the rename is unambiguous, otherwise
   flag it in the register ("scope to review"). If a block changed by more than a few
   hundred lines, read the messages and touched files before the full diff.
2. **Backend**: for each change, check whether the other repository has the same code,
   the same defect, or already the fix (reading only the block's paths on the other side).
3. **Frontend**: only if a screen block changed, capture the equivalent screens of both
   applications in the same state and size, compare them side by side and describe the
   gap (wording, empty state, error, accessibility, layout).
4. **Tooling**: if one repository adds or hardens a check, suggest the same to the other.
   At most once a month, check on the web that both remain state of the art (new tool,
   abandoned tool, new rule from the hosting platform).
5. **Structural divergence**: a `to study` block that moves triggers the comparative
   study (§ 3b); an `accepted` divergence is re-studied only on a new fact (e.g. the
   application need that justified it changes).
6. **Shared problems**: open issues of both repositories filtered by the scope keywords;
   the same symptom on both sides becomes a register entry.
7. Move the cursors.

**Silence**: no message, comment, issue or PR in A or B, no pass report. A pass without
suggestion leaves only moved cursors.

## 3. Suggestion

A suggestion is written only if it is **concrete and verified**: the change exists on one
side, the other side lacks it (checked in its code), and it applies there. No "keep an eye
on", no duplicates: a rejected suggestion comes back only with a new fact.

| Field | Content |
|---|---|
| No. and date | `S-012`, date of the pass |
| Block · direction | `HTTP client` · A → B, B → A, or shared |
| Nature | fix to port · version bump · contract drift · shared problem · screen gap · missing check · comparative study |
| Finding | what changed, with links (commits, PR, issues, captures) |
| Lead | what to do in the target repository, files concerned, effort (S/M/L) |
| Status | new · accepted · rejected (reason) · done (link) |

A status becomes "done" when the next pass sees the fix in the target repository.

## 3b. Comparative study

For a structural divergence, before any porting suggestion:

- both solutions in one sentence each, with their paths;
- pros and cons of each: security, reliability, performance, maintenance, code size, and
  above all the **application need** that may have driven the choice;
- conclusion, one of two: **converge** (direction, how, steps, effort; it becomes one or
  more suggestions) or **accepted gap** (reason in one sentence, recorded in
  `scope.yml`). Even when accepted, a fix to the shared behaviour (error codes, messages,
  timeouts) remains portable and is suggested as usual.

The study is published in the register (nature "comparative study"); the owner decides,
the agent records the decision in the divergence status.

## 4. Versioned register

- **Register version** on each publication: minor for new suggestions, patch for a
  status change. Publication date at the top.
- At the top: open suggestions by block and direction; then the full table; then the
  shared-problem register; at the bottom, the version log (version · date · what changed).
- Publish at the same place every time (same link for both projects) and keep the source
  next to `scope.yml`. Statuses decided by the teams are recorded there.

## Rules

- Read-only on A and B: the skill proposes, each project decides and ports through its own
  workflow (e.g. one issue per accepted suggestion, via `semver-batch-workflow`).
- Outside the scope nothing is read; a missing block is added through an "init" or an
  explicit request from the user, never by silently widening the scope.
- No real user data in captures or in the register.
