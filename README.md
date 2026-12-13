# agent-skills

Agent skills in the [Agent Skills](https://agentskills.io) format (`SKILL.md` + YAML frontmatter),
usable with Claude Code, opencode and any compatible agent. Skills are written in English; the
agent replies and writes deliverables in the user's language.

| Skill | Description |
|---|---|
| [`semver-batch-workflow`](skills/semver-batch-workflow/SKILL.md) | Git/GitHub workflow in semver version batches: epics and typed issues (sub-issues), GitHub Projects kanban board, patch → minor → major order, batch branch and one sub-branch per issue, a single PR to `main`, conditional preflight, time-optimized CI gates, automatic release with bump. |
| [`semver-repo-setup`](skills/semver-repo-setup/SKILL.md) | End-to-end setup of a repository with this workflow: tooling generation (`python-uv` profile, Docker option), GitHub repository and settings, `main` protection, kanban Project, backlog of epics → user stories in dated batches. |
| [`agent-team`](skills/agent-team/SKILL.md) | A team of agent sessions on one project (orchestrator, builder, tester): roles, message and acknowledgment format, single writer, permission boundaries, escalation to the human, delegated checks (🤖/👤). The project provides one role file per session. |
| [`secops-swarm`](skills/secops-swarm/SKILL.md) | Offensive security audit of an **authorized** application by a swarm of agents led by a SecOps Lead: authorization gate, reconnaissance then attack split by axis (OWASP: authn/authz, injection, secrets, config, dependencies, business logic), consolidation and debrief to the human, then findings handed to a Lawyer agent who writes the detailed report. Builds on `agent-team`. |
| [`oc-project`](skills/oc-project/SKILL.md) | Orchestration of an OpenClassrooms project (AIE or DIA track): framing from the project PDFs (mission, deliverables and defense, self-assessment sheet), objectives matrix and 👤/🤖 split, repository and kanban via `semver-repo-setup`, specs session (ADRs, Mermaid diagrams), batch-by-batch delivery via `semver-batch-workflow` with a mandatory mock defense before each merge, full defense rehearsal. |
| [`oc-oral-blanc`](skills/oc-oral-blanc/SKILL.md) | Mock defense (oral blanc): the agent plays the evaluator, asks questions grounded in the project's code and decisions, grades without indulgence, switches to learning mode (explanations, exercises) and opens the merge gate (`oc-gate`) only once everything is mastered. |
| [`beta-metrics`](skills/beta-metrics/SKILL.md) | Framing a test beta around the value promise: restate the promise as one falsifiable sentence, separate what is proven from what was never checked, find THE metric (an observable behavior measured before the intervention, relative to a volume) and discard false metrics, before/after measurement with a comparison group at the same threshold, anonymous export with no content (privacy by design, guard test) and an aggregation tool, transparency page for decision maker and tester, commitment to publish a disappointing result. Builds on `semver-batch-workflow` and `agent-team`. |
| [`product-roadmap`](skills/product-roadmap/SKILL.md) | Yearly product roadmap driven by its value: current state from the repositories, one value metric compared with controls and numeric targets to validate, five themes, a detailed value section per component, owner epics, 5 to 10 day release cadence and code size control (CodeGraph, line budget), patch / minor / major version plan with milestones, questions before freezing. Main deliverable: an interactive timeline (template provided). Builds on `beta-metrics` and `semver-batch-workflow`. |
| [`codebase-reduction`](skills/codebase-reduction/SKILL.md) | Codebase reduction effort: lines per area, dead code, deprecated code or code called only by tests (CodeGraph, knip, Rust compiler), triage of known false positives, quantified user stories with unchanged behavior; dry mode (report only) or real mode (in the batch). Builds on `semver-batch-workflow` (§4 ter). |
| [`codebase-upgrade-sync`](skills/codebase-upgrade-sync/SKILL.md) | Upgrade sync between two similar codebases: init or reset with the user (building blocks described in plain language, restated, then a targeted search by paths and keywords; otherwise a bounded global scan), silent watch of the scope only (a pass at each release filtered by files, backend diffs, screenshots of equivalent screens, quality and security CI aligned on the better of the two, comparative study or accepted gap), dated and numbered suggestions in a versioned register both projects can read. |

## Start a new project

```bash
npx skills add WillIsback/agent-skills -g --all     # once per machine (all skills, all agents)
```

Then, in the project folder, ask the agent (Claude Code, opencode…):

> Set up this repository with my semver workflow. Brief: …

## Installation

### All agents (`skills` CLI)

```bash
npx skills add WillIsback/agent-skills
```

### Claude Code (plugin marketplace)

The ten skills ship in a single `willisback-skills` plugin: one install brings them all
(each still loads on demand, based on its description).

```text
/plugin install willisback-skills --marketplace WillIsback/agent-skills
```

In two steps (Claude Code < 2.1.275):

```text
/plugin marketplace add WillIsback/agent-skills
/plugin install willisback-skills@willisback-skills
```

### Claude plugin directory

The [`directory/`](directory/) folder is a separate plugin, limited to the **3 standalone,
100 % Markdown skills** (`semver-batch-workflow`, `agent-team`, `secops-swarm`), publishable on the
[Claude plugin directory](https://claude.ai/directory) without verified organization status.
`semver-repo-setup` (scripts/templates) and the `oc-project` + `oc-oral-blanc` pair are only
accepted from a **Verified** organization; they will join the listing after verification.

To submit: `claude.ai/directory/manage` → **Submit new** → **Plugin bundle** → repository
`WillIsback/agent-skills`, *Plugin path* = `directory`. The `tests/test_directory_sync.sh` test
ensures the `SKILL.md` files in `directory/` stay exact copies of those in `skills/`.

### Manual

Copy `skills/<name>/` into `~/.agents/skills/` (opencode, generic agents)
or `~/.claude/skills/` (Claude Code).

## oc-project hooks (Claude Code)

`oc-project` provides two hooks: a trigger ("OC" in capitals and standalone, or
"openclassroom(s)" → invoke the skill) and a gate that refuses `gh pr merge` on a batch or
specs PR until the mock defense is validated for its head SHA. After installing the skills,
run the script from the folder where `oc-project` is installed:

```bash
~/.agents/skills/oc-project/scripts/install-hooks.sh   # idempotent, backs up settings.json
```

The skills also work without hooks (other agents): the gate rule is written in their
instructions.

## Tests

```bash
bash tests/run.sh   # hooks, installation, structure of every skill
```

## License

MIT
