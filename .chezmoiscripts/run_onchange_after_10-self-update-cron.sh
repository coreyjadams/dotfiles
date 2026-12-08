#!/bin/bash
set -euo pipefail

# Each machine updates itself daily from the git source of truth; no machine
# drives the others. `sync-logins local` runs chezmoi update and pi update --all;
# `hc update` updates herdr-core (on macOS the Herdr app keeps it current).
# The last run's output is in ~/.local/state/sync-logins/{cron,local}.log.
# shortcut: installed only when this script changes; if a login node loses its
# crontab, `chezmoi state delete-bucket --bucket=scriptState` and re-apply.

command -v crontab >/dev/null || { echo "WARNING: no crontab; skipping self-update cron" >&2; exit 0; }
mkdir -p "$HOME/.local/state/sync-logins"

tag='# chezmoi:self-update'
path='$HOME/bin:$HOME/.local/bin:$HOME/.pi/agent/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin'
job="30 9 * * * PATH=$path sh -c 'sync-logins local; [ \"\$(uname)\" = Darwin ] || hc update' >\$HOME/.local/state/sync-logins/cron.log 2>&1 $tag"

if { crontab -l 2>/dev/null | grep -vF "$tag" || true; echo "$job"; } | crontab -; then
    echo "==> self-update cron installed (daily 09:30)"
else
    echo "WARNING: crontab not allowed here; this machine won't self-update" >&2
fi
