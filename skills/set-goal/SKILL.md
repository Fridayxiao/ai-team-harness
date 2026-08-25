---
name: set-goal
description: Define, refine, inspect, set, complete, or block Codex goals with explicit outcomes, done conditions, scope, and focus.
---

# Set Goal

Turn the user's intent into the current thread's intended outcome, not a plan, task list, or transcript.

## Goal Format

```markdown
Goal:
[One concrete target outcome.]

Done Conditions:
- [Most important observable condition]
- [Next observable condition]

Scope:
- In:
- Out:
- Constraints:
- Context:

Focus:
- Core: [The result without which the goal has failed.]
- Secondary: [Supporting work that must not displace Core.]
- Deprioritize: [In-scope work not worth attention during this goal.]
- Self-Review: Before each new work slice and after material evidence or a stalled attempt, choose the shortest credible path to Core or a genuine Core blocker; defer lower-value work.
```

All four sections are required. `Done Conditions` define completion; they are not verification steps. Store the complete approved draft in the goal.

## Drafting Rules

- State one target outcome, not an activity.
- Make `Done Conditions` observable and order them by importance. Exclude commands, validation steps, and human-only or subjective checks.
- Make `Core` the single most important result and align it with the highest-priority done conditions. A required condition cannot be `Deprioritize`.
- Distinguish essential work from work that is merely in scope. Pursue `Secondary` only when it unblocks Core or after Core is secured.
- Include implementation details only when they are real constraints.
- Do not invent requirements or hide ambiguity behind words such as "better" or "works". Ask only when the missing information would change the goal.

## Set or Revise

Only mutate goal state when the user explicitly asks or a higher-priority instruction requires it.

1. Read the current goal when one may exist.
2. Draft or refine the full goal. Present it and get explicit user approval.
3. If no unfinished goal exists, create the goal with the exact approved Markdown, even when the tool exposes only one objective field. Check the stored result; missing sections or an unexpected summary mean setup failed.
4. Current goal tools cannot replace an unfinished goal's objective. If the approved text differs from the active goal, do not retry creation or misuse completion/blocking status. Explain that a user-controlled transition must make the active goal non-active before creating the replacement.

## Stay Focused

Before each meaningful work slice, after material new evidence, and after a stalled attempt, check:

- What is the most important unfinished part of `Core`?
- Does the next action advance it or remove a genuine blocker?
- Is there a shorter, higher-leverage path whose value better matches its cost?

If two consecutive attempts on the same subproblem produce neither Core progress nor material new evidence, do not repeat the same kind of attempt a third time. Defer it if it does not block Core. If it does, reduce the problem, change strategy, tighten the feedback loop, or report the precise blocker.

Keep this review outcome-oriented. Communicate only consequential direction changes, scope decisions, or blockers; do not expose private chain-of-thought.

## Complete or Block

- Before completion, read the stored goal and produce concrete evidence for every `Done Condition`.
- If any condition fails, is skipped, assumed, or cannot be verified by the agent, leave the goal active and report what is missing. User review is not completion evidence.
- Mark complete only when every condition in the stored goal is evidenced.
- Mark blocked only when the goal tool's blocking requirements are satisfied and progress requires user input or external state change.
