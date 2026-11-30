#!/usr/bin/env bash
# pre-commit — refuse to commit likely secrets.
#
# Scans only the lines being ADDED by this commit, plus the names of the files
# being added. Matches are reported as "file: rule" — the matching text is
# never echoed, so a leaked value is not copied into the terminal or CI log.
#
# Bypass, in order of preference:
#   - put `allow-secret` on the offending line (e.g. in a comment) for a
#     reviewed false positive
#   - SKIP_SECRET_SCAN=1 git commit ...   (whole commit, deliberate)
#   - git commit --no-verify              (skips every hook)
#
# This is a fast, dependency-free first line of defence with high-signal
# patterns. It is not a replacement for a full scanner run in CI.
#
# Install via the project-scaffold skill (`scaffold.py init` or
# `scaffold.py <dir> --install-git-hook`) or `claudia --install-git-hook`.

set -u
[ "${SKIP_SECRET_SCAN:-}" = "1" ] && exit 0

# "label::extended-regex" — matched case-insensitively against added lines.
RULES=(
  "Anthropic API key::sk-ant-[A-Za-z0-9_-]{20,}"
  "AWS access key id::AKIA[0-9A-Z]{16}"
  "GitHub token::gh[pousr]_[A-Za-z0-9]{36,}"
  "GitHub fine-grained token::github_pat_[A-Za-z0-9_]{22,}"
  "Slack token::xox[abprs]-[A-Za-z0-9-]{10,}"
  "Google API key::AIza[0-9A-Za-z_-]{35}"
  "Private key block::-----BEGIN [A-Z ]*PRIVATE KEY-----"
  "Hard-coded credential::(api[_-]?key|secret|token|passw(or)?d)[[:space:]]*[:=][[:space:]]*[\"'][A-Za-z0-9/+_=.-]{16,}[\"']"
)

# File names that should not be committed at all (templates are fine).
BLOCKED_NAMES='(^|/)(\.env|\.env\.local|\.credentials\.json|id_rsa|id_ed25519)$|\.pem$'

found=0
while IFS= read -r -d '' file; do
  if printf '%s' "$file" | grep -Eq "$BLOCKED_NAMES"; then
    echo "pre-commit: $file: credential-style file name" >&2
    found=1
    continue
  fi
  added="$(git diff --cached --no-color -U0 -- "$file" \
    | grep -E '^\+' | grep -vE '^\+\+\+ ' | grep -v 'allow-secret' || true)"
  [ -z "$added" ] && continue
  for rule in "${RULES[@]}"; do
    if printf '%s\n' "$added" | grep -Eiq -e "${rule#*::}"; then
      echo "pre-commit: $file: possible ${rule%%::*}" >&2
      found=1
    fi
  done
done < <(git diff --cached --name-only --diff-filter=ACM -z)

if [ "$found" -ne 0 ]; then
  echo "pre-commit: commit blocked. Remove the secret, mark a reviewed false" >&2
  echo "pre-commit: positive with 'allow-secret', or set SKIP_SECRET_SCAN=1." >&2
  exit 1
fi
exit 0
