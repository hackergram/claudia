# ADR-013: Borrow selected ideas from Swamp; do not adopt the tool

**Status:** Proposed — pending discussion in [#33](https://github.com/hackergram/claudia/issues/33)

## Context

[Swamp](https://swamp-club.com/) is an open-source CLI automation runtime for
AI agents ([source](https://github.com/systeminit/swamp)). It is not an agent:
the agent works out a task and writes typed definitions and YAML workflows;
Swamp then runs them repeatably and records versioned data
([overview](https://flaviocopes.com/swamp/), third-party). Its concepts are
typed reusable units ("behaviors", formerly "models"), YAML workflows,
registry extensions, vaults that inject credentials and redact output, a
versioned queryable datastore, an audit trail, and per-harness skills.

It complements rather than replaces the container practices in this repo:
isolation and sandboxing decide *where an agent runs safely*; Swamp's
contribution is *what survives once an agent has worked something out*.

**Unverified:** sources disagree about who stands behind Swamp (the GitHub
path and some summaries link it to System Initiative; the project site names a
different company), and a single tutorial says an account is now required to
initialise a repo. Licence is reported as AGPL-3.0 with an exception. None of
this is confirmed from a primary source here.

## Decision (proposed)

**Concepts to keep** (implement natively, in the repo's own idiom):

| Concept | How it would look here | Related |
|---|---|---|
| Credentials injected only when needed, output redacted | Keep credentials out of the code mount; add redaction to anything claudia prints or exports | [ADR-011](https://github.com/hackergram/claudia/blob/arjun-dev/docs/decisions/ADR-011-container-rollback-and-managed-policy.md) |
| Schema-backed, versioned record of each run | Add an explicit schema version to the `claudia index` ledger rows | [ADR-006](https://github.com/hackergram/claudia/blob/arjun-dev/docs/decisions/ADR-006-coder-session-index.md) |
| "Agent explores, runtime executes" | When an agent solves a recurring chore, commit it as a script under `scripts/` with a test, instead of re-deriving it each session | — |
| Harness-agnostic skills plus a shared instruction file | One canonical instruction file, per-tool pointers | [ADR-010](https://github.com/hackergram/claudia/blob/arjun-dev/docs/decisions/ADR-010-agents-md-canonical-instructions.md) |
| Audit trail export | Possible later: emit the ledger in a standard trace/log format | — |

**Not adopting:** the Swamp runtime itself; its extension registry (extensions
are executable code and would need review per install); anything that
introduces an account requirement or breaks the stdlib-only, offline-first
constraints in `CLAUDE.md`.

## Alternatives considered

- **Adopt Swamp wholesale** — heavy dependency, unverified provenance and
  licence implications, overlaps with what the container already provides.
- **Ignore it** — loses a few genuinely useful ideas, notably the versioned run
  record and redaction.

## Consequences

- No new dependency. The kept concepts become small, separate changes, each
  filed on its own if accepted.
- If provenance, licence and account requirements are later verified and look
  acceptable, adopting the tool for specific recurring chores can be revisited.

## Sources

- Swamp site: https://swamp-club.com/
- Swamp repository: https://github.com/systeminit/swamp
- Third-party tutorial: https://flaviocopes.com/swamp/
