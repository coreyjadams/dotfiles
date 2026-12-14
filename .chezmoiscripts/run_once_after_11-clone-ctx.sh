#!/bin/sh
# Clone the shared agent notes (see the ctx skill) to ~/ctx, and point ~/todo at
# its to-do list. A failed clone (no GitHub key yet) only warns.
[ -d "$HOME/ctx/.git" ] || GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=10" \
  git clone -q git@github.com:coreyjadams/agent-notes.git "$HOME/ctx" ||
  { echo "ctx: clone failed; rerun: git clone git@github.com:coreyjadams/agent-notes.git ~/ctx" >&2; exit 0; }
[ -e "$HOME/todo" ] || ln -s ctx/todo "$HOME/todo"
