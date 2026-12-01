# ADR-015: Offer a hardened container profile alongside the root default

**Status:** Proposed — pending discussion in [#35](https://github.com/hackergram/claudia/issues/35)

## Context

[ADR-008](https://github.com/hackergram/claudia/blob/arjun-dev/docs/decisions/ADR-008-container-runs-as-root.md)
made root the default so the container can install software at run time, and
kept a non-root `coder` user as an opt-in (`XPAL_AS_CODER=1`). It also records
that root in the container is not a security boundary: the mounts, including
the credentials volume, are writable by it.

That default is right for exploration, but some runs (long unattended agent
sessions, untrusted code) want less privilege. Today the only knob is the user.
Capability dropping, privilege-escalation limits, port publishing and the
credentials mount are not adjustable, and the Claude Code docs advise that a
container does not stop exfiltration of anything reachable inside it, so
credentials should not be mounted more widely than needed
([devcontainer docs](https://code.claude.com/docs/en/devcontainer),
[sandbox environments](https://code.claude.com/docs/en/sandbox-environments)).

## Decision (proposed)

One image and one `containerconf/`, with a single setting
`XPAL_PROFILE=root|hardened` (default `root`, so existing behaviour is
unchanged). `config.sh` turns it into run flags, extending the `USER_ARGS`
block it already has:

| Profile | Run flags |
|---|---|
| `root` (default) | none |
| `hardened` | `--user coder` with the existing `keep-id` mapping, `--cap-drop=all`, `--security-opt no-new-privileges`, no published ports unless `XPAL_PORTS` is set explicitly, `/xpal-auth` mounted read-only |

- `XPAL_AS_CODER=1` stays as an alias for the user part.
- Flags apply only when a container is created, so switching profile means
  recreating it (same as today for `XPAL_AS_CODER`).
- The run scripts print the active profile at start so it is never ambiguous.

## Out of scope / open

- **Network egress limits** (a default-deny allowlist) depend on host
  networking and extra capabilities, so they would be a documented optional
  extra, not part of the profile.
- **A read-only `/xpal-auth` may break login refresh** inside the container;
  the alternative is a per-agent credentials volume. Needs testing.
- **The `coder` user is thinner than root** (ADR-008): the uv/Python toolchain
  lives under root's home.
- Flag behaviour must be verified on a real host; these flags have not been
  run in this repository. Reference:
  [podman-run](https://docs.podman.io/en/latest/markdown/podman-run.1.html).

## Alternatives considered

- **A second Containerfile or a second `containerconf/` for hardened runs** —
  doubles maintenance and lets the two drift; the difference is run flags, not
  image contents.
- **Make hardened the default** — breaks the run-time installs ADR-008 exists
  to allow.

## Consequences

- No new files, no behaviour change by default, and the profile is visible in
  one place (`config.sh`).
- A hardened run trades convenience (no run-time `apt`) for a smaller blast
  radius; it is still a container, not a VM.

## Sources

- Claude Code devcontainer guidance: https://code.claude.com/docs/en/devcontainer
- Claude Code sandbox environments: https://code.claude.com/docs/en/sandbox-environments
- podman-run options: https://docs.podman.io/en/latest/markdown/podman-run.1.html
