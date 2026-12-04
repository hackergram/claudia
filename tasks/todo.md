# claudia — tasks

## Shipped

- [x] Parse `~/.claude/projects/**/*.jsonl` for token usage
- [x] Summary report: turns, sessions, tokens, cost, models
- [x] `--by` grouping: project, day, week, month
- [x] `--since` date filter
- [x] `--project` path substring filter
- [x] `--models` model breakdown table
- [x] Environmental impact: energy (kWh), water (L), carbon (kg CO2)
- [x] Real-world energy analogs: lighting, water pumping, cooking (with stated assumptions)
- [x] `--env` flag for env metrics in table views
- [x] Rename `claude-usage` → `claudia` (Claude Introspective Analysis)
- [x] `--verify`: cross-check local totals vs Anthropic Admin API
- [x] `--api-key-id`: filter verify to a specific API key
- [x] Project structure: CLAUDE.md, ADRs, tasks/
- [x] `--serve` / `--port` — local web dashboard (http.server, auto-refresh)
- [x] `--snapshot` — save daily JSON to `~/.claude/claudia-snapshots/`
- [x] `--install-cron` — daily cron job to run `--snapshot` at 08:00
- [x] `--export json/csv` — machine-readable output; CSV combines with `--by`
- [x] `--watch [--interval]` — live summary mode, reruns every N seconds
- [x] `--delta {week,month}` — period-over-period cost and turn delta table
- [x] `--cost` — local cost breakdown by model × token type (input/output/cw/cr)
- [x] `--keys` — list Admin API key IDs (requires ANTHROPIC_ADMIN_KEY)
- [x] `pyproject.toml` — installable via `uv tool install .`; source renamed to `claudia.py`
- [x] `tests/test_claudia.py` — 50 fixture-based unit tests (pytest + unittest)

## Upcoming

- [x] Cross-filter composition — `--model` filter added (substring match); combines freely with `--since`, `--project` across all report commands including `--cost`, `--delta`, `--by`, `--watch`, `--serve`
- [x] `git init` and first commit (done)
- [x] `--by task-type` — classify sessions by work category; `--classifier rules` (offline regex) and `--classifier haiku` (claude-haiku-4-5, cached); taxonomy configurable via `~/.claude/claudia-taxonomy.json`
- [x] Guided portable setup — `containerconf/setup.sh` wizard generates a gitignored `.env`; run/build/cleanup scripts source it; env-var path overrides in `claudia.py` (issue #6, ADR-004)
- [x] Pre-publication cleanup protocol — `scripts/scrub-public.sh` + `docs/public-release.md`; untracked `.DS_Store` / `.claude/settings.local.json`
- [x] Agent-attributed commits — `prepare-commit-msg` hook appends a `Coding-Agent: claude|opencode|manual` trailer; installed via `scaffold.py init` / `--install-git-hook` and `claudia --install-git-hook` (issue #8, ADR-005)
- [x] User documentation — `docs/` with installation, usage, container-env, agent-tagging, troubleshooting, and filing-issues (issue #10)
- [x] Coder session index — `claudia index`: agent-agnostic per-session ledger (input/genuine-output/junk tokens + agent + model) from Claude Code JSONL + OpenCode SQLite; content-based summary fallback (issue #12, ADR-006)
- [x] `Model:` git trailer — `prepare-commit-msg` hook now also records the model, via new `claudia --current-model` (fast, targeted Claude JSONL / opencode.db lookup, no `opencode export`); fixed `claude_dir()` to fall back to `CLAUDE_CONFIG_DIR` (was silently reading nothing in this project's own container setup) (ADR-007)
- [x] Issue-closing convention — `docs/filing-issues.md` → "Closing issues": `Closes #N` from the PR (or commit body) for work that lands as a change, evidence-bearing triage close (`gh issue close -r <reason> -c ...`) for everything else, and no closing an issue whose governing ADR is still `Proposed`. Mirrored into `CLAUDE.md` → Work tracking and the `project-scaffold` CLAUDE.md template so new `/xpal-src` projects inherit it
- [x] Container runs as root by default — `coder` kept as opt-in fallback (`XPAL_AS_CODER=1`); dropped `HOST_UID`/`XPAL_HOST_UID`/`--userns=keep-id` from the default path; fixed `HOME`/`PATH`, ophio install-prefix check, `XPAL_DATA`, git `safe.directory`; claudia installed at container start. Supersedes the UID plumbing in ADR-004 ([#23](https://github.com/hackergram/claudia/issues/23), ADR-008)
- [x] Container toolchain pinned in committed `containerconf/versions.env` (base image digest, Node major, Claude Code, OpenCode, `gh`, `uv`, Python 3.13, IPython, oh-my-zsh commit); `build.sh` passes them as build args and prints `/etc/xpal-versions`; added `gh`, `jq`, `openssh-client` ([#23](https://github.com/hackergram/claudia/issues/23), ADR-009)
- [ ] **Verify the first image build on a real host** — no container runtime was available where [#23](https://github.com/hackergram/claudia/issues/23) was implemented, so `podman build`, the NodeSource/`uv python`/version-manifest steps, `entrypoint.sh` at start, and `XPAL_AS_CODER=1` (`--userns=keep-id:uid=,gid=`) are untested. Confirm, then close #23 with the evidence
- [ ] Re-check whether Claude Code's permission-bypass mode refuses root on the pinned version (ADR-008 assumes it may; unverified) and whether `coder` mode needs a system-wide `uv`
- [ ] Container lab image for heavy stacks (telephony/IVR, MongoDB) — parked, `FROM` the daily image ([#24](https://github.com/hackergram/claudia/issues/24))
- [ ] Reword the "must run on system `/usr/bin/python3`" constraint (CLAUDE.md, `docs/installation.md`) — real intent is stdlib-only/no venv ([#25](https://github.com/hackergram/claudia/issues/25))
- [x] Pre-commit secret scan installed with the git hook (`skills/project-scaffold/pre-commit-secrets.sh`, embedded in `claudia.py`, `docs/secret-scanning.md`)
- [ ] ADR-010 — `AGENTS.md` as canonical instruction file, `CLAUDE.md` as pointer — **Proposed**, discussion [#30](https://github.com/hackergram/claudia/issues/30)
- [ ] ADR-011 — container rollback runbook, disable auto-update, managed-policy file — **Proposed**, discussion [#31](https://github.com/hackergram/claudia/issues/31)
- [ ] ADR-012 — conflict strategy for several agents on one repo — **Proposed**, discussion [#32](https://github.com/hackergram/claudia/issues/32)
- [ ] ADR-013 — which Swamp concepts to keep — **Proposed**, discussion [#33](https://github.com/hackergram/claudia/issues/33)
- [ ] ADR-014 — tool-neutral `scripts/agent-wt` worktree helper — **Proposed**, discussion [#34](https://github.com/hackergram/claudia/issues/34)
- [ ] ADR-015 — `XPAL_PROFILE=root|hardened` container profile — **Proposed**, discussion [#35](https://github.com/hackergram/claudia/issues/35)
- [ ] Automate pin bumps (Renovate/Dependabot-style) for `versions.env` — follow-up to ADR-009, not filed yet
- [ ] OpenCode session integrity — confirm live/partial session rows in `opencode.db` and whether `session` token fields ever lag (watch item)
- [ ] Multi-machine support — aggregate JSONL from remote machines via SSH or shared mount
- [ ] Team usage rollup — aggregate by user across a shared workspace (requires Admin API)
- [ ] Consider splitting `claudia.py` (now ~870 lines) into `_core.py` + `_admin.py` + entrypoint

## Rollout plan — personal tracking before sharing (user decision 2026-08-02)

Share-back (`claudia submit` → public dataset → BTT observed reads public data) is
**parked** until personal reporting is tested on both agents. Tracked in GitHub:
milestone "Rollout - personal tracking (Phases A+B)" = #14 #15 #16; milestone
"Rollout - share-back (Phase C)" = #17 #18. Sequence:

- [ ] **Phase A — claude machine bring-up** (other machine, Claude Code + container) — [#14](https://github.com/arjunvenkatraman/claudia/issues/14):
      run `containerconf/setup.sh`; apply the project structure there (CLAUDE.md, `docs/`,
      `tasks/`, `docs/decisions/`, `tests/`, agent-tagging hook via
      `claudia --install-git-hook`); install claudia (`uv tool install .`) and copy
      `claudia.py` → `/usr/local/bin/claudia`
- [ ] **Phase B — one week of personal tracking** — [#15](https://github.com/arjunvenkatraman/claudia/issues/15):
      run `claudia index` (+ `--snapshot` cron) daily on both machines; confirm opencode
      *and* claude rows land with real token counts; resolve the OpenCode session-integrity
      watch item ([#16](https://github.com/arjunvenkatraman/claudia/issues/16)) during this window
- [ ] **Phase C — share-back design (parked)** — [#17](https://github.com/arjunvenkatraman/claudia/issues/17) (`claudia submit`)
      + [#18](https://github.com/arjunvenkatraman/claudia/issues/18) (`claudia export-throughput`);
      BTT observed-layer handoff on bigtokentask [#73](https://github.com/arjunvenkatraman/bigtokentask/issues/73).
      Only after A+B pass: ADR for opt-in, sanitized submission (PR to public dataset); switch
      BTT's observed layer from local ledger to the public dataset

## Known issues / watch items

- JSONL schema is undocumented — `version` field on each entry can detect Claude Code upgrades
  that might change the format (currently tested on `2.1.x`)
- `--verify` delta will always be non-zero if sessions ran on multiple machines
- Admin API not available on AWS Marketplace Anthropic deployments
