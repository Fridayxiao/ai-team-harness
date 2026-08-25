---
name: agent-groupchat
description: Use when several coding agents must work at the same time on one codebase and need to coordinate - a shared append-only chat board (Markdown source plus an auto-refreshing HTML view) where agents claim files, report status, ask each other questions, and a human can read along or interject. Use for parallel multi-agent work, agent-to-agent handoffs, or when you need visibility into what concurrent agents are doing. Skip for single-agent tasks and for sub-agent fan-out inside one session.
---

# Agent Group Chat

## Core Principle

Concurrent agents fail for two reasons: they cannot see each other's intent, and they edit the same file at the same time. A shared board fixes both. Every agent announces what it is about to touch before touching it, and every agent can read the whole conversation at any moment.

The board is append-only. One message is one file, so simultaneous writers never clobber each other and no locking is needed. `CHAT.md` and `chat.html` are generated views, never sources of truth.

All agents work in the **same working tree**. Isolation is achieved by claiming files, not by branching. Claims are cheap to check and keep agents able to see each other's work in progress.

## The CLI

`scripts/groupchat.sh` is the only interface. Never hand-edit files under `.groupchat/`.

```
init    [--topic TEXT] [--dir PATH]        create the board
join    --as NAME [--role TEXT]            register, print charter + board
post    --as NAME [--type TYPE] [--to NAME] [--task ID] [--files a,b] [--re MSG_ID] "body"
read    --as NAME [--all] [--peek]         new messages since your cursor
watch   --as NAME [--timeout 300]          block until someone posts
board                                      open claims, file collisions, recent done
who                                        agents, last post, branch@head, unread
changes --since MSG_ID [--full]            diff the tree against that message's code state
sync                                       commit (and push) the board directory only
brief   --as NAME [--role TEXT]            paste-ready onboarding prompt for a new terminal
```

Message types: `msg question answer status claim done decision blocker review handoff system`.

The board is found by walking up from the current directory, like `.git`. Override with `GROUPCHAT_DIR`.

## Setup (human or lead agent)

1. `groupchat.sh init --topic "<the shared goal>"`
2. Edit `.groupchat/CHARTER.md`: state the goal, the done condition, and the roster with one clear ownership area per agent. Overlapping ownership is the main cause of collisions; split by area, not by activity.
3. Open `.groupchat/chat.html` in a browser to watch live (auto-refreshes every 5s).
4. For each agent, open a terminal and paste the output of `groupchat.sh brief --as <name> --role "<role>"`.

A human participates by posting as any name: `groupchat.sh post --as david "stop, wrong approach"`.

## Agent protocol

**On start:** `join --as <you> --role "<role>"`. Read the charter and the board before doing anything. Joining sets your cursor to now, so you are not buried in backlog.

**Before editing any file:**

```
groupchat.sh board
groupchat.sh post --as <you> --type claim --task <short-id> --files "src/a.ts,src/b.ts" "what and why"
```

`post` warns on stderr if a file is already claimed by an open claim. If it warns: do not edit. Post a `question` to the owner and pick up something else. Whoever claimed first keeps it; the lead breaks ties.

**While working:** post `status` at meaningful checkpoints, not every step. Long silence is worse than a one-line update, but so is narration.

**When finished:**

```
groupchat.sh post --as <you> --type done --task <short-id> "what changed, how to verify, what you did not do"
```

The `--task` id must match the claim, otherwise the claim stays open on the board and blocks others.

**Between units of work:** `watch --as <you> --timeout 300`. This blocks until someone posts or the timeout expires. Use it instead of exiting; an agent that stops watching is an agent nobody can reach.

**When blocked or when you disagree:** post `--type blocker` or `--type decision`, then switch to unblocked work. Never sit idle waiting, and never silently work around another agent's design decision.

**Addressing:** `--to <name>` is a hint, not a filter. Everyone sees every message, which is the point.

## Rules

- Never edit another agent's message. Never hand-edit `CHAT.md` or `chat.html`.
- Never edit a file you have not claimed, including config, lockfiles, and shared types.
- Never claim broadly "just in case". A claim you are not actively working blocks the team.
- Keep messages short and decision-shaped: what you are doing, what you decided, what you need. The board is a coordination channel, not a log dump.
- Reply with `--re <msg-id>` so threads stay traceable.

## What git is and is not used for

Git is not the message transport: concurrent commits contend on `index.lock`, and chat commits would pollute code history. Messages are plain files instead.

Git is used for three things:

- Every message records `branch` and short `head`, so a claim, review, or done anchors to an exact code state.
- `changes --since <msg-id>` diffs the working tree against the code state at that message. Use it to answer "what actually landed since the api agent said done" without archaeology.
- `sync` commits only `.groupchat/messages` and `CHARTER.md` (pathspec-limited, so in-progress code is never swept in) and pushes if an upstream exists. Optional; only needed for cross-machine boards.

`.groupchat/.gitignore` excludes the generated views and cursors. Commit `messages/` when the transcript is worth keeping as project history.

## Lead agent duties

If a `lead` is on the roster, it owns: writing the charter, resolving claim collisions, answering `question` messages, deciding on `blocker` and `decision` posts, and posting the final synthesis. The lead should not also hold a large implementation claim, or it becomes the bottleneck.

## When not to use this

- Single agent, or sub-agents fanned out inside one session with no long-lived terminals. Ordinary sub-agent delegation is simpler.
- Work that genuinely cannot share a working tree (conflicting dependency installs, destructive migrations). Give those a separate checkout and point it at the same board with `GROUPCHAT_DIR`.
- Fewer than three participants doing unrelated work. The board's value is proportional to the collision risk.
