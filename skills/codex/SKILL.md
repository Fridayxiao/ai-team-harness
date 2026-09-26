---
name: codex
description: Delegate work to the Codex CLI as a subagent. Use whenever you would spawn a fresh subagent (including one another skill calls for), for implementation work you choose to hand off, for a second opinion from a different model (design review, code review before a commit, hard diagnosis), for research, or whenever the user mentions codex.
---

# Codex as a subagent

Codex is a separate agent (an OpenAI model) that works in the same repository. You stay the user's only point of contact: you understand the goal, settle decisions with the user, write the brief, verify Codex's result, and report. Codex starts cold every run, so everything it needs must be in the brief or in files it can read.

## Roles

- **Implementer.** Decide case by case whether to hand an implementation task to Codex; small edits are usually faster to make yourself.
- **Design reviewer.** Design decisions belong to the user and you. Once you have a candidate design, ask Codex (read-only) to critique it and propose alternatives, then bring its advice to the user before the decision is final.
- **Code reviewer.** Use Codex for the review the user requires before a commit.
- **Researcher.** Docs, API behaviour, unfamiliar code.

Codex replaces fresh subagents from the Agent tool, including those another skill's steps call for: give Codex the prompt you would have given the subagent, and run several Codex jobs in parallel where the skill fans out. Parallel read-only jobs are fine; prefer a single Codex job for writing. Keep the Agent tool for forks that need this conversation's context and for claude-code-guide questions about Claude Code itself.

When Codex's review or diagnosis conflicts with your own view, show the user both positions with their evidence and let the user decide.

## Write the brief

Write the prompt to a file following [`brief-template.md`](brief-template.md). The definition of done is the core of the brief, and you verify Codex's result against it.

Before launching, reread the brief as an engineer who has never seen this conversation. They must be able to do the task, and to tell for themselves whether it is done, from the brief and the repository alone. Fill any gap before you launch.

## Choose the flags

| Task | Args after `codex exec` |
|---|---|
| Design review, diagnosis, research | `-s read-only -c web_search='"live"'` |
| Implementation | `-s workspace-write` |
| Implementation that needs network (package installs, downloads) | add `-c sandbox_workspace_write.network_access=true` |
| Review of the current diff with Codex's built-in reviewer | `review --uncommitted` (or `--base <branch>`, `--commit <sha>`) `-c web_search='"live"'`, with no `-` and stdin from `/dev/null` |
| Follow-up in the same session | `resume <session-id> -c sandbox_mode='"<mode>"'`, plus `-c web_search='"live"'` when the mode is read-only |

Always pass `-c model_reasoning_effort='"medium"'`; raise it to `"high"` or `"xhigh"` for hard diagnosis or design critique.

Codex implements directly in the working tree. Add `--worktree` when the work must be isolated: when several Codex jobs must write in parallel (give each its own), or when you are editing the same files. The worktree starts from HEAD, so it does not see uncommitted changes. Carry its diff back yourself, then remove it with `git worktree remove <path>`; the path is the `workdir:` line in the log. `resume` has no `-C` and works in the directory it is launched from, so `cd` into the worktree before a follow-up and write the log by its absolute path in the repo's `.codex-runs/`.

## Run

Keep briefs and logs in `.codex-runs/` at the repo root, named after the task. Run from the repo root:

```sh
mkdir -p .codex-runs
codex exec <args> -c "developer_instructions=$(cat ~/.claude/skills/codex/codex-instructions.md)" \
  - < .codex-runs/<task>.md 2> .codex-runs/<task>.log
```

[`codex-instructions.md`](codex-instructions.md) tells Codex that Claude Code, not the user, sends the prompt and reads the report; pass it on every new run, including `review` (`resume` keeps it). stdout carries only Codex's final answer; the transcript goes to the log. Use the Bash tool's `run_in_background` for anything beyond a quick check: background commands have no timeout, and you are notified when Codex finishes. Simple runs take 40 to 90 seconds; real tasks can take much longer.

The log's `session id:` line gives the id for `resume`; append follow-up logs to the same file. Open the log only when the exit code is nonzero, the answer is empty, or you need to see what Codex actually ran. Lines like `failed to refresh available models: request timed out` are harmless noise.

When you check on a long run and its log has not grown for 20 minutes, Codex may be hung on a dead connection (openai/codex#31376). Tell the user, and if they agree, stop the background task with `TaskStop`, which also ends Codex.

## Verify and report

Check every condition in the brief's definition of done yourself. After an implementation, read `git diff`, rerun the listed commands, and review the internal choices Codex reports making; a choice that turns out to affect users or other code goes to the user. Send problems back with a `resume` follow-up in the same session; fix only trivial issues yourself.

Treat Codex's reviews, diagnoses, and research as an external reviewer's claims, as the `receiving-code-review` skill describes, and form your own view of the key risks before reading them. Judge how much checking each finding needs: confirm against the code, a reproduction, or the cited source any finding you will act on that is consequential, surprising, or only inferred; an evidently correct minor finding needs no extra check. Codex cannot see this conversation, so a finding that contradicts a decision made with the user is not a defect. Tell the user which findings you accepted, rejected (with the reason), or could not verify.

Tell the user which parts Codex did and what you verified. Show Codex's process only when it explains a problem.
