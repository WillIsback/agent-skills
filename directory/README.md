# WillIsback Skills

Agent skills plugin in the [Agent Skills](https://agentskills.io) format, published on the
**Claude plugin directory**. It bundles WillIsback's standalone skills that can be published
without verified organization status:

- **`semver-batch-workflow`** — Git/GitHub workflow in semver version batches: typed issues,
  GitHub Projects kanban board, patch → minor → major order, batch branch and sub-branches,
  a single PR to `main`, optimized CI gates, automatic release.
- **`agent-team`** — protocol for a team of agent sessions (orchestrator, builder,
  tester): messages, acknowledgments, single writer, permission boundaries.
- **`secops-swarm`** — offensive security audit of an **authorized** application by a
  swarm of agents led by a SecOps Lead, then a detailed report written by a Lawyer agent.

## Why this subfolder?

The full repository (`WillIsback/agent-skills`) also holds `semver-repo-setup` and the
OpenClassrooms pair `oc-project` + `oc-oral-blanc`. `semver-repo-setup` and `oc-project` ship
scripts and templates, which the Directory only accepts from a **Verified** organization;
`oc-oral-blanc`, although 100 % Markdown, stays grouped with `oc-project`. This `directory/`
subfolder therefore isolates the standalone skills for immediate publication; the others
will join the listing once organization verification is obtained. The `SKILL.md` files here are
exact copies of those in `skills/`, kept in sync by `tests/test_directory_sync.sh`.

## Installation

Through the Claude plugin directory (once published), or from the repository:

```text
/plugin install willisback-skills --marketplace WillIsback/agent-skills
```

## License

MIT
