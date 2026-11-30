# ADR-012: Conflict strategy when several coding agents work on one repo

**Status:** Proposed — pending discussion in [#32](https://github.com/hackergram/claudia/issues/32)

## Context

The dev container mounts the whole source tree read-write into one container
([containerconf/run-daily.sh](https://github.com/hackergram/claudia/blob/arjun-dev/containerconf/run-daily.sh)),
and more than one agent (Claude Code, OpenCode) may be pointed at the same
repository, sometimes at the same time. Today nothing says how their work is
kept apart or merged. Git worktrees keep files from colliding while agents
work, but conflicts then surface at merge time
([Claude Code worktrees docs](https://code.claude.com/docs/en/worktrees)); the
docs also note that worktrees isolate files only — ports, databases and
processes can still collide.

## Decision (proposed)

A short, written convention in `docs/best-practices.md`:

1. **One writer per checkout.** Only one agent edits a given working tree at
   a time. Parallel agents each get their own worktree and branch (mechanics
   are specified separately).
2. **Partition by file or module** when handing out parallel tasks, so two
   branches rarely touch the same lines.
3. **One task, one branch, one PR**, kept small; merge small PRs often.
4. **Rebase on the default branch before opening the PR**, and resolve
   conflicts on the branch, not on the default branch.
5. **Say the merge order** in the PR descriptions when branches depend on
   each other.
6. **Shared runtime state is not isolated by worktrees** — give each agent
   its own ports (`run-daily.sh -p`) and data directory.
7. The existing `Coding-Agent:` / `Model:` trailers
   ([ADR-005](https://github.com/hackergram/claudia/blob/arjun-dev/docs/decisions/ADR-005-agent-git-trailers.md),
   [ADR-007](https://github.com/hackergram/claudia/blob/arjun-dev/docs/decisions/ADR-007-agent-model-trailer.md))
   make it possible to see afterwards which agent produced a conflicting change.

## Open questions

- Is there a practical limit on parallel agents? Blog posts suggest three to
  four, but that is anecdotal and not adopted as a rule here.
- Does the project want a branch-name convention that names the tool (for
  example `agent/<tool>/<topic>`)?

## Alternatives considered

- **No convention** (status quo) — works for one agent, degrades with two.
- **Lock file / queue so only one agent runs at a time** — safe but gives up
  the parallelism that makes multiple agents worth running.

## Consequences

- Cost is documentation only; enforcement stays social/tooling-light.
- Rules 2 and 5 depend on the human (or orchestrating agent) doing the
  partitioning.

## Sources

- Claude Code worktrees: https://code.claude.com/docs/en/worktrees
- Claude Code common workflows: https://code.claude.com/docs/en/common-workflows
