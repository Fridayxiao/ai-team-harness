# Harness Manifest

Last updated: 2026-12-05

## Local Skills

Maintained in this harness; not tracked against any upstream.

| Skill | Source |
|---|---|
| `i-learn` | Authored for this harness on 2026-12-02 in Chinese. Explicit-only (`disable-model-invocation: true` and `agents/openai.yaml` `allow_implicit_invocation: false`) so it never interrupts normal shipping unless invoked by hand; while active, learning and understanding take priority over project velocity, and exit is immediate when the user asks to stop. Focuses on architecture tradeoffs, underlying internals, and debugging reasoning (skipping hand-coding drills), adopts `teach`'s storage-strength, ZPD, evidence-gated learning records, and HTML micro-lesson discipline with handoff to `/teach` for large foundational gaps, and maintains a cross-project personal archive in `~/.i-learn/`. |
| `pr-readiness` | Authored for this harness on 2026-09-04; installed at `/Users/david/.agents/skills/pr-readiness`. The identical `.codex/skills` copy was removed to avoid duplication. Performs scoped pre-PR review and cleanup; complements the upstream `code-review` reporting workflow without depending on it. The global trigger is documented in README. |
| `set-goal` | Local skill strengthened on 2026-08-25 with core-focus review and a stagnation gate for long-running goals; installed to `/Users/david/.agents/skills/set-goal`. |
| `sync-up` | Written by the user (files dated 2026-11-14) and installed only at `/Users/david/.agents/skills/sync-up`; added to the harness on 2026-11-21. Its instructions are in Chinese. `SKILL.md` points to `references/files.md`, `references/sync-mode.md`, and `references/work-mode.md`, but the installed copy kept those three files at the skill root; the harness copy moves them into `references/` with no text changes, so the paths resolve. |
| `teams` | Renamed from `codex` on 2026-12-01; installed at `/Users/david/.agents/skills/teams`, and the installer archives the old `codex` copy. The user now leads from T3 Code (Beta 0.1.13) with Claude or Gemini (Antigravity) and uses Codex for implementation, review, second opinions, research, and diagnosis; the user's division is deliberately rough and will be refined with use. Each agent's strengths and the check its weakness calls for come from the user's subjective comparison of 2026-12-01 (Gemini 4 Neon, Claude Opus 5.5, GPT-6.2 Astra): Codex is literal and can end early, Claude over-engineers, Gemini sometimes hallucinates and is less steady on long tasks. In T3 Code the lead delegates through T3's `delegate_task` MCP tool, so `SKILL.md` names only the target per provider: option ids differ (`reasoningEffort` and `serviceTier` for Codex, `effort` for Claude, `thought_level` for Antigravity), read from `~/.t3/caches/*.json` on 2026-12-01; update the table when models change. T3's built-in orchestration instructions already cover the calling rules (native subagent tool versus `delegate_task`, `orchestrator_capabilities` first, async with no polling, a re-check is a new `delegate_task`, never fall back to CLIs), so the skill defers to them instead of repeating them. On 2026-12-01 the user found a lead relaying Codex's recommendations unchallenged (T3 thread "Highly Persistent Multi-Agent Systems": the lead checked three cited facts but passed on Codex's three architecture candidates as its own advice). The skill had asked only for fact checks, so Verify and report now has the lead write down its own view first, separate facts from judgments, challenge every judgment, and present its own conclusion. Claude and Gemini delegates use one fixed setting each (opus-5-5 high, gemini-4-neon high), because they mostly give another view on writing or ideas. The former `codex` skill lives on as `codex-cli/` for Claude Code outside T3 Code; its history follows. Authored on 2026-09-24 for Claude Code. Claude Code delegates implementation, reviews, diagnosis, and research to the Codex CLI through `codex exec`, and uses it in place of fresh subagents. On 2026-12-01 the user excluded writing and discussion (drafting documents and prose, talking ideas through), which stay with Claude or Agent tool subagents. Long runs use Claude Code background tasks, which have no timeout (verified on 2026-09-25 with a 131-second Codex run under a 60-second timeout); an earlier detached runner script was removed because it duplicated that and kept Codex running after Claude Code exited. `brief-template.md` requires every brief to carry a checkable definition of done; `codex-instructions.md` is passed as Codex `developer_instructions` so Codex knows Claude Code, not the user, sends its prompts. `agents/openai.yaml` makes it explicit-only for Codex, which should not invoke it on itself. On 2026-11-29 `run.sh` was added because each run repeated the same flag assembly, session-id lookup, and per-mode `resume` flags; it runs in the foreground of a Claude Code background task, so `TaskStop` still ends Codex (verified), unlike the removed detached runner. It saves the answer with `-o` and records the session in `.codex-runs/<task>.session`, including the model, effort, and service tier, because `codex exec resume` otherwise falls back to the config's model and effort (verified: a `gpt-6.2-astra` session resumed as `gpt-6.2-sol high`). `--level` and `--speed` encode the user's model policy of 2026-11-29; update the mapping in `run.sh` when models change. On 2026-12-02 the user made standard speed the default instead of Fast: `run.sh` defaults to `--speed standard` (`service_tier="default"`) and the T3 Code table passes `"serviceTier": "default"`; Fast (`priority`) and `ultrafast` are used only when the user asks for more speed. The standard tier is passed explicitly rather than left to the Codex config so a `resume` of an older Fast session can switch back with `--speed standard`. On 2026-12-05 the user asked that related work for any delegate stay in one thread so the delegate keeps its context; `SKILL.md` now continues the delegate's thread for later steps, fixes, and questions, and starts a new thread for independent reviews and re-checks, a different delegate or unrelated task, and a thread that has gone wrong. In T3 Code, `delegate_task` returns `childThreadId` (seen in Antigravity transcripts of 2026-12-01 and 2026-12-03), and `t3_thread_send` to a finished child starts a new task in that thread with its earlier context unless `freshContext` is set (tool description, read 2026-12-05; not yet exercised). T3's built-in orchestration instructions say every new delegate review or re-check is a new `delegate_task`, never a `t3_thread_send`; the skill keeps that, because a thread that did the work would grade work it already believes in. Outside T3 Code, `resume` reapplies the recorded mode's sandbox, so the next step in another mode (a fix after a `read` diagnosis) continues the session with `--session`. `--session` covers the user's request to look at and continue their own Codex sessions: Claude asks Codex for the session's progress as a new turn of that session (`codex exec resume <id>`) instead of parsing the rollout JSONL or `state_*.sqlite`. The user accepted the extra turns. Codex holds a per-thread writer lock (`~/.codex/thread-writer-locks`), and a second writer fails with `already has an active writer` instead of corrupting the session (verified). `--fork` is the fallback for a session the user keeps open; it is not the default because every fork is a full session file carrying the original's name (150 to 200 KB per fork of a 351 KB session). Codex 0.171.0 has no non-interactive command to list sessions, so `sessions.sh` reads internal files: rollout mtimes and first lines under `~/.codex/sessions`, and `~/.codex/session_index.jsonl` for names. `session_index.jsonl` alone cannot answer "which sessions today": it gains a line only when a session is named, not when it is used. Names are not unique, so the skill passes ids. Older rollouts are compressed to `.jsonl.zst`; `sessions.sh` matches only `.jsonl`, which covers sessions active on the given dates. Recheck `sessions.sh` if Codex changes its storage. OpenAI's `openai/codex-plugin-cc` (v1.0.6, checked 2026-11-29) was considered and not adopted: its review commands are user-only (`disable-model-invocation`), its rescue path rewrites the prompt through a Sonnet forwarder, and it returns Codex output verbatim instead of having Claude verify it; its adversarial-review prompt is a candidate for `.scratch/pstack-adoption/issues/02-absorb-ideas.md`. Flag behaviour verified against codex-cli 0.171.0: `review --uncommitted` rejects a custom prompt, a later `-c` overrides an earlier one, and `service_tier="default"` runs at standard speed. |

## Upstream Skills

Every other active skill is a verbatim copy of an upstream directory. [`upstream-skills.tsv`](../upstream-skills.tsv) is the source of truth for each skill's repository, path, and the commit it currently matches; `scripts/sync-upstream-skills.sh` updates all of them to their repositories' default branch. See README for the update procedure.

### Policy

- Upstream skills follow upstream. Their content, frontmatter (including Claude-only keys such as `disable-model-invocation` and `argument-hint`), and `agents/openai.yaml` are never edited locally, so invocation policy is whatever upstream ships. Codex 0.164.0 loads skills carrying the Claude-only keys (checked 2026-11-12).
- Before 2026-11-12 the harness removed those frontmatter keys to satisfy `skill-creator`'s `quick_validate.py`, and added local `agents/openai.yaml` files to `receiving-code-review` (display metadata) and `review-animations` (explicit-only in Codex). Both adaptations were dropped at the user's request.
- When upstream deletes or moves a skill, the sync script stops and reports it. Archive the skill or fix its path; do not keep a stale copy active.
- Adding a skill from an upstream repository is a user decision. Matt's `in-progress`, `deprecated`, `misc`, and `personal` buckets are not mirrored.

### Notes on specific upstream skills

- Matt's `handoff` and `implement` replace the archived local `write-handoff` and `delivery-loop`. `research` is required by `wayfinder`'s research ticket flow.
- `triage` was added at the user's request on 2026-11-21 to start using an issue tracker. When it is installed, `setup-matt-pocock-skills` also sets up its label vocabulary, so run setup in a repo before the first `/triage`.
- `design-taste-frontend` (taste-skill v2.5.1 as of 2026-11-12) bundles about 37 MB of assets, including about 21 MB of photographs (jpg, jpeg, webp) that are git-ignored at the user's request and restored by the sync script; its scripts need Node 22+ and Chrome, Edge, or Chromium. It no longer has a separate redesign skill.
- `web-design-guidelines` fetches its rules from `vercel-labs/web-interface-guidelines` at run time.
- pstack skills (`reframe`, `unslop`, `sharpen`, `why`, `benchmark-checklist`, `how`) come from `backnotprop/pstack`, a standalone mirror of Cursor's `cursor/plugins/pstack` (Poteto, MIT; license at `licenses/pstack-MIT.txt`). They were added on 2026-11-30 from `cursor/plugins` and switched to the mirror on 2026-12-01. The mirror keeps every `SKILL.md` identical to Cursor's except Cursor-specific wording, and adds `agents/openai.yaml` with `allow_implicit_invocation: false` to each skill marked `disable-model-invocation`, because Codex ignores that mark. Without it, both skills appeared in Codex's startup prompt; with it, they do not (checked with `codex debug prompt-input` on codex-cli 0.171.0). The mirror says it carries only harness-neutral wording and bug fixes and sends behaviour changes upstream; it can lag Cursor by about a day. If it stops syncing, switch back to `cursor/plugins` and accept the Codex prompt entries. `sharpen`, `why`, `benchmark-checklist`, and `how` were added on 2026-12-01. `how` tells the agent to spawn a read-only subagent; under the global instructions that subagent is a read-only Codex run, not an Agent tool subagent. `benchmark-checklist` names Linux tools (`nproc`, `strace -c`, `pidstat`); on macOS use the equivalents. Considered and not added on 2026-12-01: `blast-radius` (left for later), `technical-writing`, `correct`, `create-verification-skill`, and the skills that overlap existing ones or fan out Claude-only subagents (`arena`, `swarm`, `interrogate`, `architect`, `figure-it-out`, `no-comments`, `reflect`, `recall`, `ketchup`, `bro`, `teach`, `tdd`, `show-me-your-work`, the `principle-*` skills). `unslop` targets English prose and is stricter than the global instructions (no dashes or parentheses as dashes, "may" as the only hedge). `interrogate` runs through pstack's `arena`, which references `poteto-mode` and a model settings file; in Claude Code the mirror maps its Gemini seat to the session model, so every adversary would be Claude. A local adaptation that uses Codex is pending in `.scratch/pstack-adoption/issues/02-absorb-ideas.md`.
- `show-me` is copied from `humanlayer/skills`; its license is at `licenses/humanlayer-skills-LICENSE.txt`. Matt's skills are MIT, at `licenses/mattpocock-skills-MIT.txt`.
- Sync history: [2026-10-24](skill-update-audit-2026-10-24.md), [2026-11-12](skill-update-audit-2026-11-12.md).

### Rename Migration

The v1.1.0 planning rename was applied atomically:

- `to-prd` → `to-spec`
- `to-issues` → `to-tickets`

No aliases are retained. Keeping both names would duplicate trigger surfaces and let old planning behavior continue drifting.

## Archived Workflow Skills

Retired at the user's request on 2026-11-12 and preserved under `archive/retired-2026-11-12/skills/`: `codebase-advisor` (local, derived from shadcn's `improve`), `consultation-brief` (local), `reuse-opportunity-review` (local; overlapped Matt's `retro`), and `review-animations` (`emilkowalski/skills@4061b67`; overlapped `emil-design-eng`).

`agent-team` (local, Chinese-language team-composition rules with software, product, research, and scientific-research references) was never part of the harness; it lived only in `~/.agents/skills`. It was retired at the user's request on 2026-11-18 and moved to `~/.agents/skills-archive/retired-2026-11-18/agent-team/`. Its members were meant to be Codex runs, and the `codex` skill already covers briefing, definition of done, and verification; separate Codex sessions already isolate stages with different goals and context. If scientific-research collaboration (the user leads the research, agents act as discussion and critique partners) becomes a need, its `references/scientific-research.md` is the part worth reviving as a small skill.

`redesign-existing-projects` is preserved under `archive/retired-2026-11-12/skills/`. Upstream `Leonxlnx/taste-skill` merged it into `design-taste-frontend` and deleted it on 2026-10-19 (`825e306`); the archived copy matches `3c7017d`.

`agent-groupchat` was retired at the user's request on 2026-10-24. The complete source is preserved under `archive/retired-2026-10-24/skills/agent-groupchat/`, with its dedicated test at `archive/retired-2026-10-24/tests/test-groupchat.sh`; both are excluded from installation. The source was authored in this harness on 2026-08-14 and simplified on 2026-09-05 to messages, advisory file claims, and optional rendered snapshots. Installed copies are archived separately because they can differ from this source snapshot.

`musk-5-step` is preserved under `archive/retired-2026-09-04/skills/`. Its mandatory five-stage workflow and fixed outputs add process overhead; requirement questioning and simplification are covered by Matt's skills and repository instructions.

The following former active skills and supporting artifacts are preserved under `archive/retired-2026-08-25/` and excluded from installation:

| Archived Item | Reason |
|---|---|
| `skills/delivery-loop` | Its end-to-end orchestration conflicts with Matt's composable `implement` flow. |
| `skills/idea2implement` | Its idea-to-delivery orchestration overlaps `grill-with-docs`, `wayfinder`, `to-spec`, and `to-tickets`. |
| `skills/improve` | Original target-only advisor skill retained under its old name; its broad-audit behavior lived on as `codebase-advisor` until that was also retired on 2026-11-12, while architecture-only surveys remain owned by Matt's `improve-codebase-architecture`. |
| `skills/write-handoff` | Replaced by Matt's `handoff`. |
| `skills/clarify-and-reuse` | Its broad automatic workflow overlaps Matt's explicit grilling and model-invoked research/design skills; its reuse-first behavior was intentionally not retained. |
| `skills/verification-before-completion` | Its verification gate duplicates Matt's `implement`/`code-review` flow and the repository's AGENTS instructions. |
| `docs/evals/idea2implement*` | Evaluation material retained with the archived skill. |
| `plugins/orchestrated-delivery/skills/delivery-loop` | Plugin copy retired on 2026-08-25; the remaining plugin was archived on 2026-10-24. |

## Archived Personal Plugins

| Plugin | Original Source | Archive Path |
|---|---|---|
| `orchestrated-delivery` | `/Users/david/plugins/orchestrated-delivery` | `archive/retired-2026-10-24/plugins/orchestrated-delivery/` |

Retired on 2026-10-24 because current Codex tool instructions and the `agents-manager` project rules cover its requirements. The plugin has no unique tools or scripts. The archive preserves the complete plugin, including the 28-line `codex-thread-manager` revision from 2026-10-16 and its metadata; it is excluded from installation.

## Agents

| Agent | File |
|---|---|
| `code-reviewer` | `agents/code-reviewer.toml` |

On 2026-11-20 the harness copy of `code-reviewer.toml` was replaced with the installed `~/.codex/agents/code-reviewer.toml` (edited 2026-09-05), which adds a Simplicity review axis and drops the pinned `model`. The earlier harness version is in the initial commit `178d9da`.

`architect`, `bug-reproducer`, `docs-maintainer`, `docs-researcher`, `product-designer`, and `security-auditor` were archived to `archive/retired-2026-11-20/agents/` on 2026-11-20. The user confirmed they were outdated and unused; none of them was installed in `~/.codex/agents`.

## Portability Notes

- Skill directories are self-contained copies; the harness does not depend on the original source paths at runtime.
- Local sync excludes `.system`, archive directories, plugin caches, and Cloudflare-published skills unless explicitly retained. Retired installed skills live in the sibling `~/.agents/skills-archive/` tree because Codex recursively discovers `SKILL.md` files under `~/.agents/skills`.
- The install script defaults to `~/.agents/skills` so multiple agent tools can consume the same skill directory.
- Agent TOML files are Codex-specific and should be copied to a Codex agents directory when used.
