#!/bin/sh
# Clone the shared agent notes (see the ctx skill) to ~/ctx, and point ~/todo at
# its to-do list. A failed clone (no GitHub key yet) only warns.
[ -d "$HOME/ctx/.git" ] || GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=10" \
  git clone -q git@github.com:coreyjadams/agent-notes.git "$HOME/ctx" ||
  { echo "ctx: clone failed; rerun: git clone git@github.com:coreyjadams/agent-notes.git ~/ctx" >&2; exit 0; }
# Mirror that renders the members-only Pages site; bin/sync pushes to it best-effort.
git -C "$HOME/ctx" remote get-url gitlab >/dev/null 2>&1 ||
  git -C "$HOME/ctx" remote add gitlab ssh://git@gitlab-master.nvidia.com:12051/coreya/agent-notes.git
[ -e "$HOME/todo" ] || ln -s ctx/todo "$HOME/todo"
