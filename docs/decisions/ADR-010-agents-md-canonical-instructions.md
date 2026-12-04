# ADR-010: Make AGENTS.md the canonical agent-instruction file; CLAUDE.md points at it

**Status:** Proposed — pending discussion in [#30](https://github.com/hackergram/claudia/issues/30)

## Context

claudia already treats more than one coding agent as first-class: the
`Coding-Agent:` trailer ([ADR-005](https://github.com/hackergram/claudia/blob/arjun-dev/docs/decisions/ADR-005-agent-git-trailers.md))
and the session ledger ([ADR-006](https://github.com/hackergram/claudia/blob/arjun-dev/docs/decisions/ADR-006-coder-session-index.md))
both cover Claude Code and OpenCode, and the dev container installs both CLIs.
But project instructions live only in `CLAUDE.md`, so any other agent starts
without them, and the instructions drift if a second file is ever hand-copied.

[AGENTS.md](https://agents.md) is a plain-Markdown convention for agent
instructions that many coding tools read (the site lists Codex, Cursor, Gemini
CLI, Aider, Copilot, Jules, Windsurf, Zed and others). The nearest file in the
directory tree wins, and an explicit user prompt overrides it.

## Decision (proposed)

- `AGENTS.md` at the repo root holds the project instructions (everything
  currently in `CLAUDE.md`).
- `CLAUDE.md` becomes a thin pointer to it — an `@AGENTS.md` import, or a
  symlink where the host supports it — plus any Claude-Code-only notes.
- The `project-scaffold` skill generates both files so new projects inherit
  the layout.
- Follow-up (separate change): widen the `Coding-Agent:` allowlist beyond
  `claude | opencode | manual` once each additional tool's environment marker
  is known.

## Open questions — to resolve before accepting

- **Does Claude Code read `AGENTS.md` natively?** Third-party sources disagree
  and none of the primary docs consulted
  ([memory/CLAUDE.md docs](https://code.claude.com/docs/en/common-workflows))
  settled it. The pointer approach works either way, but should be verified
  against the pinned version ([ADR-009](https://github.com/hackergram/claudia/blob/arjun-dev/docs/decisions/ADR-009-container-toolchain-pinning.md)).
- **Does OpenCode read it, and from where?** Unverified here.
- **Symlink vs `@` import** — symlinks are fragile on some filesystems and
  Windows checkouts; the import form needs confirming for each tool.

## Alternatives considered

- **Keep `CLAUDE.md` only.** Zero work, but other agents get nothing.
- **Hand-maintain both files.** Guaranteed drift.
- **Generate one from the other in CI.** More moving parts than a pointer.

## Consequences

- One source of truth for instructions across agents.
- A one-time rename and a pointer file in this repo; scaffold template change.
- Tools that ignore `AGENTS.md` still work through the `CLAUDE.md` pointer
  only if they follow imports — to be confirmed per tool.

## Sources

- AGENTS.md format: https://agents.md
- Claude Code common workflows: https://code.claude.com/docs/en/common-workflows
