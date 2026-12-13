---
name: codebase-reduction
description: Codebase reduction work (William's method, WillIsback) - contain the code inflation produced by agents by measuring lines per zone, finding dead code, deprecated code or code called only by tests (CodeGraph index, knip, Rust compiler, text search), sorting out false positives, then proposing and delivering user stories with a line target and unchanged behavior. Dry mode (report and draft issues, no code touched) or real mode (sub-branch of the batch). Use for the cleanup task of a minor or major batch (§4 ter of semver-batch-workflow), for a dead or deprecated code scan, or when asked to reduce, slim down or compact a codebase.
---

# Codebase reduction

Method by William Derue (GitHub: WillIsback) to keep a codebase clear and compact while
agentic development adds code with every batch. It plugs into `semver-batch-workflow`
(§4 ter: a cleanup before each minor or major) and delivers in batches.
Project-independent; the tools below cover TypeScript/JavaScript and Rust, replace them
with their equivalents for another language (e.g. `vulture` in Python).
Reply to the user and write the report and issues in the user's language.

Two modes:

- **dry**: steps 0 to 5. Report and draft issues, no file modified, nothing pushed.
- **real**: steps 0 to 7, inside the current batch.

## Tools

| Need | Tool |
|---|---|
| Lines per zone, large files | `scripts/reduction.py mesurer <repo> [--seuil 500]` |
| Symbols with no caller | CodeGraph (`npm i -g @colbymchenry/codegraph`, `codegraph init`), then `scripts/reduction.py candidats <repo> [--json f]` |
| TypeScript: unused files, exports, dependencies | `npx knip` |
| Rust: private dead code | `dead_code` warnings from `cargo check`; dependencies: `cargo machete` or `cargo udeps` |
| Deprecated | `git grep -n -E '@deprecated|#\[deprecated|#\[allow\(dead_code\)\]'` |

CodeGraph has no "dead code" command: the script reads its SQLite database read-only.
The `.codegraph/` index stays local (it ignores itself); delete it after a one-off scan.
Subcommands, `--seuil` and verdicts are the script's identifiers: type them as is.

## 0. Do not redo what is done

- Read the open and recent cleanup issues, and their "Discarded" or "Left to the owner's
  decision" sections: propose nothing listed there again without a new fact.
- Scan the **most advanced batch branch** (e.g. `feat/X.Y.0`), not `main`: batches in
  progress often already removed part of the candidates.

## 1. Measure

`reduction.py mesurer`: non-empty lines, production and tests apart (inline Rust tests
after `#[cfg(test)]` count as tests, otherwise a Rust file looks twice as big), the ten
heaviest zones, production files above the threshold (500 by default). Compare with
the total noted in the previous batch's PR.

## 2. List the candidates

`codegraph init` (or `codegraph sync`), then `reduction.py candidats`. Verdicts:

- `mort_probable` (likely dead): no caller in the index, name found only once in the repository;
- `tests_seulement` (tests only): called only from tests;
- `a_verifier` (to check): no caller in the index but the name appears elsewhere.

## 3. Cross-check

knip for TypeScript, `cargo check` for Rust, search for deprecated markers. A candidate
confirmed by two sources is solid; a single-source candidate is checked by hand
(`codegraph callers <name>`, `git grep -w`).

## 4. Sort

Each candidate gets a final verdict with its proof: *confirmed dead*, *tests only*,
*useless export* (remove the `export` keyword), *false positive* or *to decide* (product
choice, e.g. a one-off script whose result is archived).

Known false positives, to discard outright:

- constructors, Rust trait implementations (`eq`, `deref`, `write_*`);
- methods called through an interface or a dependency type (the index does not follow the call to the implementation);
- methods of object literals called dynamically;
- functions registered by a macro or a decorator (commands, routes, handlers);
- top-level constants of a script, used outside any function;
- framework entry points called by naming convention, and global type declarations;
- for knip: tools launched by a wrapper rather than by a `package.json` script, and
  sub-projects with their own `package.json`. Declare them in `knip.json` rather than sorting them again.

Unused exported types are usually kept: they document the exported signatures.

## 5. Propose (end of dry mode)

A short report: table of zones (step 1), table of retained candidates (candidate,
lines, verdict, proof), list of what is discarded and why. Then one user story per
zone, with:

- the semver impact (`refactor`: none on its own), the batch's epic;
- the **unchanged behavior** rule: existing tests stay green, no test removed;
- a **line target** to remove;
- a separate **compaction** story per file above the threshold (splitting does not reduce:
  aim at removing duplicates and useless abstractions).

Removing a public symbol from a published library changes its API: the story then carries
the matching bump (minor in 0.x, otherwise major).

## 6. Reduce (real mode)

One batch sub-branch per story (`<type>/<version>-<task>`), then the repository's checks
(formatting, lint, typing, full tests once before the commit). First build what the tests
need (binary, data, service), else unrelated failures hide the result. Update the docs that cite the removed code.

## 7. Record (real mode)

In the PR: total before → after (`reduction.py mesurer`), tests passed, what was discarded.
The new total is the next batch's comparison point; regenerate the code map when the
repository publishes one (§4 ter of `semver-batch-workflow`).
