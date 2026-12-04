# Secret scanning (pre-commit)

`claudia --install-git-hook` (or the project-scaffold skill) installs a second
hook next to the agent-tagging one: a `pre-commit` check that refuses to commit
likely secrets. It is dependency-free bash, so it works in the container and on
a bare host.

## What it checks

Only what the commit **adds** — the added lines, and the names of added files.

| Rule | Example shape |
|---|---|
| Anthropic API key | `sk-ant-…` |
| AWS access key id | `AKIA…` |
| GitHub tokens | `ghp_…`, `github_pat_…` |
| Slack token | `xox…-…` |
| Google API key | `AIza…` |
| Private key block | `-----BEGIN … PRIVATE KEY-----` |
| Hard-coded credential | `password = "…16+ chars…"` (also `secret`, `token`, `api_key`) |
| Credential-style file name | `.env`, `.env.local`, `.credentials.json`, `id_rsa`, `id_ed25519`, `*.pem` |

Templates such as `.env.example` are allowed.

A block prints `file: possible <rule>` and nothing else — the matching text is
never echoed, so a leaked value is not copied into your terminal or CI log.

## Overrides

In order of preference:

1. Put `allow-secret` on the offending line (for example in a trailing
   comment) for a reviewed false positive.
2. `SKIP_SECRET_SCAN=1 git commit …` — skips the scan for one commit.
3. `git commit --no-verify` — skips every hook, including agent tagging.

## Limits

- It is a fast first line of defence with high-signal patterns, not a full
  scanner. It will miss unusual formats and cannot see history that was
  committed before the hook was installed.
- Hooks are local and can be bypassed; run a full scanner in CI for anything
  you publish.
- Anything already committed and pushed must be treated as exposed: rotate
  the credential, then clean the history.

## Install and test

```bash
claudia --install-git-hook /path/to/repo   # installs both hooks; never overwrites an existing one
python3 -m unittest tests.test_claudia      # includes TestSecretScanHook
```

The canonical script is
[skills/project-scaffold/pre-commit-secrets.sh](https://github.com/hackergram/claudia/blob/arjun-dev/skills/project-scaffold/pre-commit-secrets.sh);
`claudia.py` carries an embedded copy that a test keeps in sync.
