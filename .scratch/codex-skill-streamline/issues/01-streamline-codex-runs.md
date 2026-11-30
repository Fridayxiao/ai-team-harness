# Make Codex runs less tedious and use more of Codex

Status: resolved

## Context

The user found the `codex` skill's workflow too tedious and felt it did not use Codex's features well. Every run repeated the same manual steps: pick flags from a table, inline `codex-instructions.md` with `$(cat …)`, find the session id in the log, re-add sandbox and search flags on `resume`, and `cd` into a worktree before a follow-up. The skill also had no model policy, and Claude could not pick up a session the user had run in Codex.

OpenAI's `openai/codex-plugin-cc` (v1.0.6) was considered and not adopted. Its review commands are user-only (`disable-model-invocation`), its rescue path rewrites the prompt through a Sonnet forwarder, and it returns Codex output verbatim instead of having Claude verify it.

## Decisions

- Keep the local skill and add a thin wrapper, `skills/codex/run.sh`. It runs in the foreground of a Claude Code background task, so `TaskStop` still ends Codex.
- Model policy from the user: `--level normal` is `gpt-6.2-sol` high, `hard` is `gpt-6.2-astra` high, `hardest` is `gpt-6.2-astra` max. Speed defaults to fast (`priority`); `ultrafast` only on sol, only when the user asks.
- Record model, effort, and tier per task, because `codex exec resume` otherwise falls back to the config's model and effort.
- To look at or continue the user's own Codex session, ask Codex in that session (`--session <id>`) instead of parsing its transcript. The user accepts the extra turns. `--fork` is a fallback only, because every fork is a full session file with the original's name.
- `sessions.sh` lists the user's sessions active since a date, because Codex has no non-interactive command for it.
- Adversarial review (from the plugin's prompt) is deferred; see `.scratch/pstack-adoption/issues/02-absorb-ideas.md`.

## Done when

- [x] `run.sh` covers read, write, write-net, review, and resume, and records what `resume` needs.
- [x] `--level` and `--speed` apply the model policy and survive `resume`.
- [x] `--session` continues a user session; a busy session fails cleanly with `already has an active writer`.
- [x] `sessions.sh` lists today's sessions without reading `state_*.sqlite` or session content.
- [x] Each behaviour above was run against codex-cli 0.171.0 in a scratch repository.
- [x] Codex reviewed `run.sh` and `SKILL.md`; accepted findings were fixed.
- [x] `docs/manifest.md` records the decisions; skills reinstalled to `~/.agents/skills` and `~/.claude/skills`.

## Comments

2026-11-30: Resolved. Not verified: whether a session that is open but idle in the IDE holds the writer lock; whether the "subagent of Claude Code" developer instructions left in a continued session affect the user's later turns there. The `--level`, `--session`, `--fork`, and `sessions.sh` additions were tested live but not reviewed by Codex.
