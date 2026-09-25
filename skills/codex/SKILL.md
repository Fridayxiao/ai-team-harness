---
name: codex
description: Delegate work to the Codex CLI as a subagent. Use whenever you would spawn a fresh subagent (including one another skill calls for), for implementation work you choose to hand off, for a second opinion from a different model (design review, code review before a commit, hard diagnosis), for research, or whenever the user mentions codex.
---

# Codex as a subagent

Codex is a separate agent (an OpenAI model) that works in the same repository. You stay the user's only point of contact: you understand the goal, settle decisions with the user, write the brief, verify Codex's result, and report. Codex starts cold every run, so everything it needs must be in the brief or in files it can read.

## Roles

- **Implementer.** Decide case by case whether to hand an implementation task to Codex. Weigh the cost of a brief and a run of a minute or more against the size of the work; small edits are usually faster to make yourself.
- **Design reviewer.** Design decisions belong to the user and you. Once you have a candidate design, ask Codex (read-only) to critique it and propose alternatives, then bring its advice to the user before the decision is final.
- **Code reviewer.** Use Codex for the review the user requires before a commit.
- **Researcher.** Docs, API behaviour, unfamiliar code.

Codex replaces fresh subagents from the Agent tool, including those another skill's steps call for: give Codex the prompt you would have given the subagent, and run several Codex jobs in parallel where the skill fans out. Keep the Agent tool for forks that need this conversation's context and for claude-code-guide questions about Claude Code itself.

When Codex's review or diagnosis conflicts with your own view, show the user both positions with their evidence and let the user decide.

## Write the brief

Write the prompt to a file following [`brief-template.md`](brief-template.md): context, task, scope, constraints, definition of done, and report. The definition of done is the core of the brief: a set of checkable conditions that together mean the task is complete, written for the task type as the template describes. You verify Codex's result against those same conditions.

Before launching, reread the brief as an engineer who has never seen this conversation. They must be able to do the task, and to tell for themselves whether it is done, from the brief and the repository alone. Fill any gap before you launch.

## Choose the flags

| Task | Args after `codex exec` |
|---|---|
| Design review, diagnosis, research | `-s read-only -c web_search='"live"'` |
| Implementation | `-s workspace-write` |
| Implementation that needs network (package installs, downloads) | add `-c sandbox_workspace_write.network_access=true` |
| Review of the current diff with Codex's built-in reviewer | `review --uncommitted` (or `--base <branch>`, `--commit <sha>`) `-c web_search='"live"'`, with `/dev/null` as the prompt file |
| Follow-up in the same session | `resume <session-id> -c sandbox_mode='"<mode>"'`, plus `-c web_search='"live"'` when the mode is read-only |

Read-only tasks get live web search because Codex's default (`"cached"`) searches only an OpenAI-maintained index, which can be stale for docs and API behaviour. Implementation tasks follow the user config, since live pages can carry injected instructions and those runs can write files.

Always pass `-c model_reasoning_effort='"medium"'`, the user's chosen default; raise it to `"high"` or `"xhigh"` for hard diagnosis or design critique. Pass it explicitly because the effort `codex exec` actually uses has differed from the user config. Codex implements directly in the working tree. Add `--worktree` only when the work must be isolated, for example when you are editing the same files in parallel; its worktree starts from HEAD, so it does not see uncommitted changes, and you must carry its diff back yourself. `resume` has no `-C` and works in the directory it is launched from, so `cd` into the worktree (the `workdir:` line in `stderr.log`) before a follow-up.

`resume` resets the sandbox to the config default (`workspace-write`), which is why the follow-up row sets it explicitly.

## Run and wait

Launch with the bundled script. It detaches Codex from the Bash call, so no tool timeout can kill a long run:

```sh
RUN=$(~/.claude/skills/codex/scripts/codex-run start brief.md -s workspace-write -c model_reasoning_effort='"medium"')
~/.claude/skills/codex/scripts/codex-run wait "$RUN"
```

`wait` blocks until Codex finishes and prints the exit code, session id, and final answer. Run it in the foreground with the maximum Bash timeout when you have nothing else to do, or with `run_in_background` when you want to work in parallel; you are notified when it returns. If the wait itself is cut off, Codex keeps running: call `wait` again. Simple runs take 40 to 90 seconds; real tasks can take much longer.

Each run gets a dir under `.codex-runs/` at the repo root, named by start time; git ignores the whole folder. Earlier runs stay there, so a new session can find their results. The run dir holds `prompt.md`, `last.md` (final answer), `stderr.log` (full transcript), `pid`, `session_id`, and `exit_code`. `wait` exits with an error if the process is gone without writing `exit_code`. Work from the final answer. Open `stderr.log` only when the exit code is nonzero, the answer is missing, or you need to see what Codex actually ran. Lines like `failed to refresh available models: request timed out` are harmless noise.

If `exit_code` is still absent and `stderr.log` has not grown for 20 minutes, Codex may be hung on a dead connection (openai/codex#31376). Tell the user, and stop it with `pkill -f "$RUN/last.md"` if they agree.

## Verify and report

Treat Codex's answer as a claim. Check every condition in the brief's definition of done yourself. After an implementation, read `git diff`, rerun the listed commands, and review the internal choices Codex reports making; a choice that turns out to affect users or other code goes to the user. Send problems back with a `resume` follow-up in the same session; fix only trivial issues yourself. For reviews and research, check the cited code or sources before you rely on a finding.

Tell the user which parts Codex did and what you verified. Show Codex's process only when it explains a problem.

## Limits

- MCP tool calls that need an approval are cancelled inside `codex exec`, because nobody can answer the prompt (openai/codex#24135). When a task depends on such a tool, brief Codex to use shell commands and files instead.
- Codex refuses to run outside a Git repository unless given `--skip-git-repo-check`.
