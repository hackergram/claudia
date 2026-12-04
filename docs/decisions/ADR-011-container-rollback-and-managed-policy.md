# ADR-011: Document container rollback; disable auto-update; ship a managed-policy file

**Status:** Proposed — pending discussion in [#31](https://github.com/hackergram/claudia/issues/31)

## Context

[ADR-009](https://github.com/hackergram/claudia/blob/arjun-dev/docs/decisions/ADR-009-container-toolchain-pinning.md)
pins the toolchain in `containerconf/versions.env`, so a rebuild is
reproducible and a pin revert is effectively a rollback. Three gaps remain:

1. **No written rollback procedure.** The mechanism exists but the steps
   (revert the pin, rebuild, recreate, what is lost) are not documented.
2. **Auto-update is not turned off.** A pinned CLI can still update itself at
   run time and silently diverge from `/etc/xpal-versions`. Claude Code's
   devcontainer guidance pins the version and sets `DISABLE_AUTOUPDATER=1`
   ([devcontainer docs](https://code.claude.com/docs/en/devcontainer)).
3. **No managed policy in the image.** Claude Code reads
   `/etc/claude-code/managed-settings.json`, and a
   `permissions.disableBypassPermissionsMode` setting can block the
   permission-bypass flag (same page). The image ships neither.

## Decision (proposed)

- Add a **"revert a pin" runbook** to `containerconf/README.md`: edit
  `versions.env` (one file), `./build.sh`, recreate, verify with
  `/etc/xpal-versions`; note that anything not promoted into the Containerfile
  is lost on recreate (already true per
  [ADR-008](https://github.com/hackergram/claudia/blob/arjun-dev/docs/decisions/ADR-008-container-runs-as-root.md)).
- Set `DISABLE_AUTOUPDATER=1` in the image environment for the pinned CLIs.
- Ship a small `containerconf/managed-settings.json`, copied to
  `/etc/claude-code/managed-settings.json` at build time, containing only
  conservative guardrails (for example disabling bypass mode on the hardened
  profile).

## Honest limits

- Inside the default root container, root can edit the policy file. It is a
  guardrail against mistakes, **not** a security boundary — consistent with
  ADR-008's note that root in the container is not a boundary for a hostile
  workload. Stronger enforcement needs the host-side or server-managed routes
  described in the [Claude Code docs](https://code.claude.com/docs/en/sandbox-environments).
- The exact setting names, file location and the `DISABLE_AUTOUPDATER`
  behaviour were taken from the linked docs and **must be re-verified against
  the pinned Claude Code version before this ADR is accepted.**

## Alternatives considered

- **Leave updates on and rely on the manifest** — drift is then detected after
  the fact rather than prevented.
- **Policy only via host MDM / server-managed settings** — right for teams,
  out of scope for a single-developer container.

## Consequences

- Rebuilds stay the only way the toolchain changes, which is the property
  ADR-009 set out to guarantee.
- Small additions to the image and README; no change to `claudia.py`.

## Sources

- Claude Code devcontainer guidance: https://code.claude.com/docs/en/devcontainer
- Claude Code sandbox environments: https://code.claude.com/docs/en/sandbox-environments
