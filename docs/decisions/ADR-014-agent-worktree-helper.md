# ADR-014: A small tool-neutral helper to give each agent its own worktree

**Status:** Proposed — pending discussion in [#34](https://github.com/hackergram/claudia/issues/34)

## Context

[ADR-012](https://github.com/hackergram/claudia/blob/arjun-dev/docs/decisions/ADR-012-concurrent-agent-conflict-strategy.md)
proposes "one writer per checkout": parallel agents each work in their own git
worktree and branch. Claude Code has this built in (`claude --worktree <name>`
creates a worktree on its own branch, and subagents can opt in with
`isolation: worktree`; see the
[worktrees docs](https://code.claude.com/docs/en/worktrees)). Other agents,
OpenCode included, have no equivalent, and the container mounts the whole
source tree into one place, so a consistent layout and branch convention has to
come from the project.

## Decision (proposed)

Add one small script, `scripts/agent-wt`:

- `agent-wt <tool> <topic>` runs
  `git worktree add ../<repo>-wt/<tool>-<topic> -b agent/<tool>/<topic>` from
  the default branch and prints the path to `cd` into. It refuses to run when
  that branch or directory already exists.
- `agent-wt --list` shows the active agent worktrees.
- `agent-wt --done <tool> <topic>` removes the worktree once its PR has merged
  (and only if it has no uncommitted changes).
- Branch convention: `agent/<tool>/<topic>`, where `<tool>` matches the
  `Coding-Agent:` values from
  [ADR-005](https://github.com/hackergram/claudia/blob/arjun-dev/docs/decisions/ADR-005-agent-git-trailers.md).
- Add `*-wt/` to `.gitignore` templates.
- Plain bash plus git, no new dependencies, usable from any agent or by hand.

## Honest limits

- Worktrees isolate files only. Ports, databases and processes can still
  collide; give each agent its own ports (`run-daily.sh -p`) and data directory.
- Worktrees share the repository's `.git` directory, and gitignored files such
  as `.env` are not copied into a new worktree, so a task that needs one must
  copy it deliberately.
- Claude Code's own `--worktree` remains fine for Claude-only sessions; this
  helper is the common denominator, not a replacement.

## Alternatives considered

- **Only document the raw `git worktree` commands** — no enforcement of the
  naming convention, easy to get wrong.
- **Rely on each tool's built-in isolation** — not available everywhere.

## Consequences

- One script and one convention; the cleanup subcommand avoids stale worktrees.
- Depends on the human or orchestrating agent calling it; nothing enforces use.

## Sources

- Claude Code worktrees: https://code.claude.com/docs/en/worktrees
- git-worktree reference: https://git-scm.com/docs/git-worktree
