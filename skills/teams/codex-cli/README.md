# Codex through its CLI

Use this outside T3 Code, where `delegate_task` is not available. The rest of the workflow (who does what, the brief, verifying and reporting) is in [`../SKILL.md`](../SKILL.md).

Run every job through [`run.sh`](run.sh) in this directory (normally `~/.claude/skills/teams/codex-cli/run.sh`), from anywhere inside the repository. For `read`, `write`, and `write-net`, first write the brief to `.codex-runs/<task>.md` at the repository root. Name the task after what it does, using letters, digits, `-`, and `_`.

| Task | Command |
|---|---|
| Design review, diagnosis, research | `run.sh read <task>` |
| Implementation | `run.sh write <task>` |
| Implementation that needs network (package installs, downloads) | `run.sh write-net <task>` |
| Review of a diff with Codex's built-in reviewer (no brief) | `run.sh review <task> --uncommitted` (or `--base <branch>`, `--commit <sha>`) |
| Follow-up in the same session | `run.sh resume <task> <<'EOF'` with the follow-up prompt, then `EOF` |
| Next step of a task in another mode, such as the fix after a `read` diagnosis | `run.sh write <new task> --session <id>`, with the id from `.codex-runs/<task>.session` |
| Look at or continue a session the user ran in Codex | `run.sh read <task> --session <session id>` (see below) |

Other arguments after the task name go to `codex exec` unchanged, for example `--worktree` or `-c key=value`. Choose the sandbox through the mode and the model through `--level` and `--speed` (below), not through `-s`, `-m`, or `-c` overrides of those settings, because `resume` reapplies only what the script recorded. The script sets the sandbox, live web search for read-only modes, the model, effort, and speed, and [`codex-instructions.md`](codex-instructions.md) as developer instructions, which tell Codex that Claude Code, not the user, sends the prompt and reads the report. It records the session id, mode, working directory, model, effort, and speed in `.codex-runs/<task>.session`, so `resume` continues with the same settings in the same directory; without them `codex exec resume` falls back to the config's model and effort. A task name with a recorded session cannot start a new run; use `resume` or a new name.

stdout carries Codex's final answer followed by a `[run.sh]` line with the exit code and file paths (`answer=(none)` when this attempt produced no answer); the answer is also saved to `<task>.out.md` and the transcript to `<task>.log`. On a nonzero exit the script prints the last log lines. Open the log only when that is not enough or you need to see what Codex actually ran. Lines like `failed to refresh available models: request timed out` are harmless noise. The script creates `.codex-runs/.gitignore` so these files stay out of commits and out of `review --uncommitted`.

Use the Bash tool's `run_in_background` for anything beyond a quick check: background commands have no timeout, and you are notified when Codex finishes. Simple runs take 40 to 90 seconds; real tasks can take much longer. When you check on a long run and its log has not grown for 20 minutes, Codex may be hung on a dead connection (openai/codex#31376). Tell the user, and if they agree, stop the background task with `TaskStop`, which also ends Codex. A stopped first run records no session, so retry it under a new task name; a stopped `resume` keeps the session.

## Model, effort, and speed

Pick the level from how hard the task is; the user set this policy:

| `--level` | Model and effort | Use for |
|---|---|---|
| `normal` (default) | `gpt-6.2-sol`, `high` | Ordinary tasks |
| `hard` | `gpt-6.3-astra`, `high` | Difficult or complex tasks: hard diagnosis, design critique, changes across many modules |
| `hardest` | `gpt-6.3-astra`, `max` | The most difficult and complex tasks, where `hard` is not enough |

Speed defaults to `--speed standard` (the `default` service tier). Use `--speed fast` (the `priority` tier) only when the user asks for more speed, and `--speed ultrafast` only when they ask for more than that, and only at level `normal`; the script rejects it on astra. `resume` keeps the recorded level and speed; pass `--level` or `--speed` to a `resume` to change them for that and later follow-ups.

## The user's own Codex sessions

When the user asks you to look at or continue a session they ran in Codex (desktop app, IDE, or terminal), ask Codex in that session rather than reading its transcript. `--session <session id>` on `read`, `write`, or `write-net` sends the brief as the next turn of that session, so Codex answers with the session's full context, and later `resume` calls continue it. The user accepts the extra turns in their session. Run from the same project the session worked in.

1. Find the session id with [`sessions.sh`](sessions.sh) `[YYYY-MM-DD]`, which lists the user's sessions active since that date (default today) as name, source, project directory, and id. It reads Codex's internal files, since Codex has no command for this. Match the name the user gives against that list and pass the id, because names are not unique.
2. Write a brief asking Codex to report the session's progress: the goal, what was done, what was verified and how, what is left, and open questions. Then run `run.sh read <task> --session <session id>`.
3. Show the user the report before acting on it. To have Codex continue the work, start a `write` task with `--session` and a new brief, or `resume` the task for more questions.

Codex lets one process write a session at a time. If the run fails with `already has an active writer`, the session is open or running in Codex; ask the user to close it, or, with their agreement, use `--fork <session id>` instead, which continues a copy and leaves the original untouched. Each fork is a full new session file with the original's name, so do not fork by default.

Pick the level as for any task; continuing a session does not keep its original model.

## Worktrees

Codex implements directly in the working tree. Add `--worktree` when the work must be isolated: when several Codex jobs must write in parallel (give each its own), or when you are editing the same files. The worktree starts from HEAD, so it does not see uncommitted changes. The `[run.sh] worktree=<path>` line gives its location, and `resume` runs there automatically. From the repo root, carry its changes back, including new and binary files:

```sh
git -C "<path>" add -A && git -C "<path>" diff --cached --binary HEAD | git apply
```

If `git apply` fails, the worktree still holds the work; resolve the conflict before going further. Remove the worktree with `git worktree remove --force "<path>"` only after `git status` shows the changes in the repository.
