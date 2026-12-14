---
name: ctx
description: Corey's persistent agent notes in ~/ctx (git repo coreyjadams/agent-notes, cloned on every machine). Use at the start of work in a project to load what earlier sessions learned, whenever you learn something a future session on any machine would need (a working command, a pitfall, where something is, a user rule), and when he says "remember", "note this", "write that down", or asks what we know about a project.
---

# ctx: shared notes

`~/ctx` is one git repo that every agent on every machine reads and writes.

| Path | What |
|---|---|
| `projects/<key>.md` | The project's memory: rules, commands, pitfalls, where things are |
| `notes/<key>/<topic>.md` | Longer notes: designs, investigations, findings, run logs |
| `todo/todo.md` | Corey's to-do list; follow the `todo` skill |
| `bin/sync` | Commit, pull --rebase, push |

`<key>` is the main worktree path of the current git repo (or the working
directory outside git) relative to `$HOME`, leading dots dropped: `~/QMC` →
`QMC`, `~/pno-split/physicsnemo-ops` → `pno-split/physicsnemo-ops`, `~` → `home`.

```sh
root=$(git worktree list --porcelain 2>/dev/null | sed -n '1s/^worktree //p'); root=${root:-$PWD}
case $root in "$HOME") key=home;; "$HOME"/*) key=${root#"$HOME"/};; *) key=${root#/};; esac
key=$(printf %s "$key" | sed 's#^\.*##; s#/\.*#/#g')
```

## Read

- Run `~/ctx/bin/sync` first to pull.
- pi already loads `projects/<key>.md`. Other agents: read it yourself.
- `ls ~/ctx/notes/<key>/` and read what is relevant to the task.

## Write

- Short facts that future sessions need (rules Corey gave, commands that work,
  pitfalls and fixes, locations): edit `projects/<key>.md`, one bullet per
  point, under 100 lines. pi also curates this file itself.
- Anything longer, or a result worth keeping: `notes/<key>/<topic>.md`, with a
  dated `# Title` and a one-line summary at the top.
- Edit with exact replacements; never rewrite another session's text you did not
  need to change.
- Then run `~/ctx/bin/sync "<what changed>"`. If it reports a conflict, tell
  Corey; do not force-push or reset.
- Committing and pushing `~/ctx` this way is pre-approved. No other repo is.
- Never write secrets, tokens, passwords, or private keys.

## Browse

`cd ~/ctx && quarto preview` gives a searchable site with a "Recent changes" page.
