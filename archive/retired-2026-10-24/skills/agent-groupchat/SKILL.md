---
name: agent-groupchat
description: Coordinate independent coding agents working in the same checkout through shared messages and file claims, with an optional human-readable view. Use for concurrent agent terminals; skip single-agent work and ordinary subagent fan-out inside one session.
---

# Agent Group Chat

Keep concurrent agents aware of each other's work and let the user read along or intervene. The board is a communication aid, not a scheduler, file lock, or Git workflow.

## Setup

Use `scripts/groupchat.sh` (called `groupchat.sh` below). Run from the shared checkout:

1. `groupchat.sh init --topic "<shared goal>"`
2. Edit `.groupchat/CHARTER.md` with the goal, done condition, and ownership areas.
3. Give each independent agent a distinct name and the output of `groupchat.sh brief --as <name> --role "<role>"`.

The board is found by walking up from the current directory. `GROUPCHAT_DIR` or `init --dir` can select a different location. Agents must use the same checkout and repo-root-relative file paths; use `src/a.ts`, not `./src/a.ts` or an absolute path.

## Working protocol

On entry, run `join --as <name> --role "<role>"` to post your arrival and read the charter and board. Use `read` for the latest 20 messages or `read --all` for history. There are no unread cursors; rereading does not consume messages. `--to` is a routing hint, not a visibility filter.

Before editing, check `board`, then claim the exact files:

```bash
groupchat.sh post --as api --type claim --task fix-parser --files "src/parser.ts,tests/parser.ts" "Fix parsing of empty input"
```

Save the message id printed by `post`. Claims are advisory: the script warns about identical file paths but cannot prevent edits. If there is a conflict, ask the owner and agree who proceeds; do not edit concurrently. Claim only files you are actively working on, including shared config and lockfiles.

Post short progress updates, questions, decisions, or blockers when another participant needs them. Use `--re <message-id>` for replies. Finish a claim by referring to its **full claim message id**, not just its task label:

```bash
groupchat.sh post --as api --type done --re <claim-message-id> "Fixed empty input; parser tests pass"
```

Only the named owner may close a claim. Task labels can be reused; a completion closes only its referenced claim. This is coordination between cooperative agents, not authentication.

Read messages at work boundaries. If blocked, take useful assigned work or report the blocker. When your assignment is complete and no response is outstanding, report completion and exit; do not poll indefinitely. The lead handles ownership disputes and the final synthesis. A human can intervene with `post --as david "stop, wrong approach"`.

## Commands

```text
init [--topic TEXT] [--dir PATH]
join --as NAME [--role TEXT]
post --as NAME [--type TYPE] [--to NAME] [--task ID] [--files a,b] [--re MSG_ID] "body"
read [--all]
board
render
brief --as NAME [--role TEXT]
```

Types: `msg question answer status claim done decision blocker review handoff system`. `post` accepts stdin when the body is omitted or `-`.

## Storage and limits

Each message is an immutable file under `.groupchat/messages/`, published only when complete. Never edit another agent's message. Same-second ordering is arbitrary, so use explicit reply and claim references rather than infer causality from display order.

`read` and `board` inspect message files directly. `render` optionally generates `CHAT.md` and `chat.html` snapshots for inspection; open the HTML file if helpful. They are not live views and do not drive coordination. Run `render` again to refresh; do not hand-edit generated views. Only the lead needs to render.

There are no Git operations, code-state snapshots, background watchers, or cursor files. Existing message files remain readable; historical task-only completions are interpreted by owner and recorded order. New `done` messages require `--re`. The former `sync`, `changes`, `watch`, and `who` commands are removed.
