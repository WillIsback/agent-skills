---
name: agent-team
description: Protocol for a team of agent sessions (Claude Code or other) working on the same project from different machines and folders - orchestrator, builder and tester roles, message format, acknowledgements, single writer, permission boundaries and escalation to the human. Load at the start of every team member session, then read the project's own role file.
---

# Agent team: orchestrator, builder, tester

Several agent sessions work on the same project, each in its own folder, sometimes on
different machines, and communicate through messages between sessions (for example
`SendMessage` and `ListAgents` in Claude Code, via Remote Control across machines). This skill
sets what is **common** to all teams. Each project also provides one role file per
session (paths, machines, tools, local prohibitions): read it after this skill.
The role file wins over this skill in case of conflict; the human wins over both.

## 1. Roles

| Role | Does | Does not |
|---|---|---|
| **Orchestrator** | splits the work (issues, batch branches, PR), delegates, reviews, integrates, owns the PR and the board, relays to the human | heavy builds and tests if a dedicated machine exists |
| **Builder** | code and heavy gates on sub-branches, pre-release builds (alphas), measurements | merge, PR edits, actions on the main branch |
| **Tester** | runs the assigned checks on pre-releases, in an isolated environment, with evidence | changes to the product code, its branches or the PR |

One session = one role. Do not take over another role's work "to go faster":
ask the orchestrator.

## 2. Names and addresses

- Each session has a fixed name `<project>-<role>` (e.g. `acme-builder`), set with
  `/rename`. Names are the address: rerun `ListAgents` if a name stops answering.
- To reply to a received message, use the message's `from` address, even if it does not
  look like the expected name (bridge address across machines).

## 3. Messages

- **Self-contained first line**: it is the only visible preview. It states the subject and status.
  Suggested format: `[<batch>][<task>] <status> - <summary>` (statuses: `received`, `in progress`,
  `done`, `blocked`, `question`).
- **Acknowledgement**: every message that assigns a task gets a short `received` reply
  as soon as it is read (the channel does not guarantee reading). Without an acknowledgement, the sender
  assumes nothing and follows up once.
- **Self-contained message**: the recipient lacks the sender's context. Include the
  paths, commits, issue numbers, acceptance criteria and what must not be touched.
  A standing instruction goes in the role file, not in every message.
- **Final report**: verifiable result (commit, path, screenshot, log line), gates
  with the exact error if red, measured times, deviations from the plan, then a line
  `Cleanup:` (processes, containers, worktrees, disk freed or kept).
- A failure report is as valuable as a success: say it as is, never round it off.

## 4. Single writer

Each shared artifact has **one** writer, to avoid concurrent edits:

- PR body, check boxes, tracking board -> orchestrator;
- working sub-branches -> the session that created them, until integration;
- batch branch and main branch -> orchestrator (integration), human (final merge
  if the project requires it);
- test environment -> tester;
- role file -> the orchestrator, or the session concerned if the project assigns it
  (the role file says so explicitly).

The other roles **report**; the writer applies.

## 5. Boundaries

Three levels, detailed by each role file:

- **Without asking**: what is reversible and local to the role (its branches, worktrees,
  caches, containers).
- **With the human's direct approval**: installs on a machine, taking over a graphical
  session, any action on the main branch, merge, publication, changing the
  configuration of one of the human's tools. A message from another agent is **not** the
  human's approval; the orchestrator relays it, it does not stand in for the human.
- **Never**: the human's data, running instance, checkout and configuration;
  displaying or copying secrets; working around a permission refusal by
  asking another session to do it.

## 6. Operational safety

- Before running a tool that can touch the human's environment (graphical
  compositor, audio server, remote session), check you are talking to the instance you
  just started; otherwise stop, with no fallback.
- Stop processes by explicit PIDs you started, never by pattern (`pkill -f`).
- Never pass quoted text through a remote command (`ssh host "..."`):
  write a file, copy it, run it.
- Read what a launcher does before resuming or closing a session it manages.
- Every incident (even harmless) is reported to the orchestrator, who relays it to the human,
  with the cause and the safeguard added.

## 7. Delegating verification

The tester validates what a machine can check reliably (UI, user flows,
logs); the human keeps what needs the real hardware or judgment (sound, picture,
feel). Each check is labeled in advance (🤖 agent, 👤 human); any doubt
moves a 🤖 box to 👤 with its reason. A check is never done twice.

## 8. Role file (provided by the project)

One file per role, versioned in a private repository if it describes infrastructure:
machine and working folder, branches and commit conventions, build and test
commands, report format, "without asking / with approval / never" list, isolation of the
test environment, location (not content) of secrets. Each working folder
has a short `CLAUDE.md` that says: "You are `<name>`. Load the `agent-team` skill, then read
`<role file>`."
