---
name: teams
description: Delegate work to another agent (Codex, Claude, or Gemini), through T3 Code's `delegate_task` or, outside T3 Code, the Codex CLI. Use whenever you would spawn a fresh subagent (including one another skill calls for); for implementation work you choose to hand off; for a second opinion from a different model (design review, code review before a commit, hard diagnosis); for research; or whenever the user mentions codex, delegating, or the team.
---

# Agent team

You lead. You stay the user's only point of contact: you understand the goal, settle decisions with the user, write the brief, verify the delegate's result, and report. A delegate starts cold in a new thread, so everything it needs must be in the brief or in files it can read; a delegate's existing thread keeps what it has already read, tried, and decided.

## Who does what

The user's division of work, kept rough for now:

- **Codex** does the work: implementation, code review, second opinions, research, reading code, hard diagnosis, math and science. It follows instructions literally and can stop early, so state the scope and the definition of done precisely, and check that it finished every part.
- **Claude** suits architecture, discussion, writing, and long autonomous work whose requirements are not fully spelled out. It tends to over-engineer, so state what is out of scope and check the result for additions nobody asked for.
- **Gemini** suits architecture, divergent thinking, discussion, writing, images and other visual input, and very long context. It sometimes states things that are not true and is less steady on long tasks, so confirm its factual claims and keep its tasks short.

Prefer handing anything except writing to Codex, as you would hand it to a subagent; this is a preference, not a rule. Decide case by case whether to hand off implementation; small edits are usually faster to make yourself. When you want another view on architecture, writing, or an idea, ask one of the other two.

- **Design reviewer.** Design decisions belong to the user and you. Once you have a candidate design, ask a delegate on a different model from yours (read-only) to critique it and propose alternatives, then bring its advice to the user before the decision is final.
- **Code reviewer.** When you want a code review, use Codex.
- **Adversarial reviewer.** When you want a change or design attacked rather than reviewed, ask a delegate, Codex by default, to break it. Have it keep repros in a scratch directory and report, for each finding, the exact command, its output, and the output the intent requires. For a design, that run is a prototype or a probe of the current code. No findings is a valid result. Rerun each command yourself and keep only the findings whose output shows the failure.

Delegates replace fresh subagents, including those another skill's steps call for: give the delegate the prompt you would have given the subagent, and run several in parallel where the skill fans out. Parallel read-only work is fine; let one delegate at a time write in a checkout.

When a delegate's review or diagnosis conflicts with your own view, show the user both positions with their evidence and let the user decide.

## Write the brief

Write the brief following [`brief-template.md`](brief-template.md). The definition of done is its core, and you verify the result against it.

Before launching, reread the brief as an engineer who has never seen this conversation. They must be able to do the task, and to tell for themselves whether it is done, from the brief and the repository alone. Check that completing the task would advance the user's goal, and that the brief leaves open the choices the user left open. Fill any gap before you launch.

When a misunderstanding would cost substantial rework (an ambiguous goal, a design choice, a long task), make the first task a plan, with nothing changed yet: what the delegate will deliver, how that serves the user's goal, and the assumption its approach depends on. Correct the plan against the goal, then send the task and its definition of done to the same thread.

## Split the work

Decide how many delegates the work needs before launching any. Reviews the user requires always go to their reviewer. For other work, do it yourself when reading the delegate's result would cost about as much as doing the work. Give a single question or a change in one area to one delegate. Run several in parallel for parts that do not depend on each other's choices, or for independent answers to one question when comparing them is worth verifying each; keep them few, usually four at most.

Divide the work in one of two shapes:

- **Slices.** Each delegate owns a distinct part: its own files, questions, or modules. Each brief names its slice and the other slices, so the delegate stays inside its own.
- **Race.** Several delegates, often on different models, get the same brief. Before launching, decide how you will use the results: the first that passes, the best one, or a combination.

Parallel delegates cannot see each other's choices. Settle the choices their parts must share (an interface, names, a data shape) before launching and put them in every brief, or give those parts to one delegate. When the results come back, every slice needs one; report a missing or failed slice as a gap, never as a pass.

## Run

### Keep related work in one thread

Send related work to the thread that already holds its context, whichever delegate owns it. Continue that thread for the next step of the same task, fixes to its own work, questions about its answer, and changes the user asks for along the way. The follow-up says what changed and what to do now; the thread already holds the original brief, so repeat only what has changed, and keep the follow-up's definition of done as checkable as a brief's.

Start a new thread when the context would mislead rather than help:

- an independent review or re-check of a delegate's work, since its own thread would grade work it already believes in;
- a different delegate, or an unrelated task;
- a thread that has gone wrong: it keeps returning to a path you ruled out, or the user changed the plan it was built on.

A new thread's brief carries everything it needs, including findings from the earlier thread.

### In T3 Code

When T3 Code's `delegate_task` tool is available, T3's own orchestration instructions say when to use it instead of your native subagent tool and how to call and follow it; follow them. Put the brief in `task`, set `role`, and choose `target` from this table. `orchestrator_capabilities` lists what is available; if a model in the table is missing, tell the user rather than picking another.

| Delegate | `providerInstanceId` | Level or task | `model` | `options` |
|---|---|---|---|---|
| Codex | `codex` | normal (default) | `gpt-6.2-sol` | `{"reasoningEffort": "high", "serviceTier": "default"}` |
| | | hard | `gpt-6.3-astra` | `{"reasoningEffort": "high", "serviceTier": "default"}` |
| | | hardest | `gpt-6.3-astra` | `{"reasoningEffort": "max", "serviceTier": "default"}` |
| Claude | `claudeAgent` | architecture, long autonomous work | `claude-opus-5-6` | `{"effort": "high"}` |
| | | discussion, writing | `claude-opus-5-5` | `{"effort": "high"}` |
| Gemini | `antigravity` | | `gemini-4-neon` | `{"thought_level": "high"}` |

Pick the Codex level from how hard the task is: `hard` for hard diagnosis, design critique, or changes across many modules; `hardest` only where `hard` is not enough. Codex runs at standard speed by default. Use `"serviceTier": "priority"` (Fast) only when the user asks for more speed, and `"ultrafast"` only when they ask for more than that, and only on `gpt-6.2-sol`.

Keep the `childThreadId` that `delegate_task` returns. To continue that thread, call `t3_thread_send` with its `threadId` and the follow-up as `message`; a send to a finished child starts a new task in the same thread, with its earlier context, and returns a `taskId` you follow like any delegated task. T3's own instructions make every review or re-check a new `delegate_task`, which matches the rule above.

For parallel writers, or a writer while you edit the same files, use `isolation: "worktree"`. That checkout starts from your last commit, so commit or pass on anything the delegate needs from your uncommitted edits.

### Outside T3 Code

Without `delegate_task`, for example in Claude Code on its own, only Codex is available, through its CLI: follow [`codex-cli/README.md`](codex-cli/README.md). Never use the CLI inside T3 Code.

## Verify and report

Check every condition in the brief's definition of done yourself. After an implementation, read `git diff`, rerun the listed commands, and review the internal choices the delegate reports making; a choice that turns out to affect users or other code goes to the user. Fix small problems yourself. Send larger ones back to the thread that did the work, with the findings.

A delegate's answer is input to your judgment, not your answer. Codex in particular takes the question literally and stays with conventional options, so its conclusions can be well sourced and still miss what the user wants. Do not let its framing become yours:

1. Before you read the result, write down your own view: what the user is really after, the hard constraints, and what a good answer would look like.
2. Separate facts from judgments. Check facts (what the code does, what a source says, a measured number) against the code, a reproduction, or the cited source, in proportion to how much rides on them. Challenge every judgment (a recommendation, a ranking, the way the problem is framed, a conclusion): does it serve the user's goal or only the question as written, what premise does it rest on, and does it survive comparison with your own view?
3. Give the user your own conclusion. Never relay a delegate's recommendations as they stand: say which you adopt and why, which you reject and why, and where the delegate changed your mind and on what evidence.

For reviews, also follow the `receiving-code-review` skill. A delegate cannot see this conversation, so a finding that contradicts a decision made with the user is not a defect. Tell the user which findings you accepted, rejected (with the reason), or could not verify.

Read the delegate's lessons (what blocked it, what it tried, what worked). Keep the ones that are non-obvious and would help later work in this project, following the user's Project Knowledge instructions; check a lesson's facts before you keep it, and tell the user what you kept and where.

In your report to the user, lead with the result measured against the user's goal, then what needs the user's decision, then the shortest evidence that establishes both. Cut what would not change what the user knows or decides: restated context, routine checks once that evidence is enough, the delegate's process. Show process only when it explains a problem. End with one line on which delegate did which part and what you verified.
