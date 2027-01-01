---
name: engineering
description: Engineering rules for design, implementation, data, security, failure handling and testing. Use before designing, writing, changing or testing code, including small edits and bug fixes, and when preparing Git commits.
---

# Engineering

Uncertainty about extra design is a reason to leave it out. Uncertainty about correctness is a reason to investigate.

## Design and implementation

- Resolve consequential design decisions before implementation. When important assumptions remain uncertain, run small, bounded experiments before committing to a design.
- Verify assumptions that affect correctness. Check unfamiliar or uncertain API behavior against documentation or code. Base bug fixes on evidence of their cause. Measure performance before and after optimizing.
- Solve the current problem with a simple design. Avoid unrelated changes. Generalize only when a second real use case warrants it. Check existing capabilities before adding dependencies. Prefer reliable, well-maintained libraries for common tasks. Minimize custom code and keep dependencies proportionate to the problem.
- Aim for elegant architecture and code that reflect the domain. Preserve long-term design integrity when making local implementation choices. Let business goals and domain boundaries guide the architecture. Give modules clear responsibilities and small, stable interfaces. Keep related behavior together. Make each module easy to understand, verify and change independently, so that changes have limited, predictable effects. Limit dependencies and make their direction explicit. Avoid coupling layers through shared mutable state.
- Before writing or changing TypeScript, read [`typescript-best-practices`](../typescript-best-practices/SKILL.md). Follow the project's conventions where they differ. The principle skills it names are not installed; skip them.
- Make user interfaces accessible with clear feedback and recovery. Keep rendering efficient and asynchronous interactions responsive and predictable.

## Data, security and recovery

- Make data flow, ownership, contracts and trust boundaries explicit. Convert data where contracts differ. Validate untrusted input at trust boundaries. Enforce authentication, authorization, least privilege and user or tenant isolation where applicable. Keep secrets out of source code and prevent sensitive data leaks.
- Add defensive checks only for identified, realistic failure modes or explicit requirements. Rely on established internal guarantees. Handle errors where recovery or reporting is meaningful. Never swallow failures, disguise them as success or continue in an invalid state. Keep failures diagnosable.
- Keep state consistent across concurrent or repeated operations, interruptions, failures and cancellation. Bound retries and resource use. Release resources once they are no longer needed, on every exit path. Assess compatibility and recovery according to risk. Reuse existing rollback or recovery mechanisms when sufficient.

## Testing

Strongly prefer end-to-end (E2E) tests for complex behavior, using them alone when they adequately cover the relevant risks. Leave repeatable setup instructions, steps and inspectable results showing each assertion and its outcome.

When E2E tests cannot reliably expose or diagnose a failure, explain why and use a focused integration or unit test. Identify realistic failure modes and expected outcomes. Before implementing the behavior, write and run the test and confirm it fails for the expected reason.

Each test must verify meaningful behavior, guard against a regression or enforce a contract. Avoid tests that merely mirror implementation details. Keep test scaffolding proportionate.

## Git commits

- **Timing.** When the user or repository instructions authorize local commits, commit each logical change as soon as it passes verification. Otherwise leave edits uncommitted. Pushing and rewriting history require separate authorization.
- **Scope.** Give each commit one purpose so it can be reviewed, verified and reverted independently. Include the tests and documentation it needs. Split changes that could be accepted separately, keeping each intermediate version usable without later commits.
- **Staging.** Inspect staged and unstaged changes first. Select only the paths or hunks in scope and preserve unrelated edits and their staging. If you cannot isolate the change safely, leave it uncommitted and explain why.
- **Verification.** Review the exact diff to be committed. Run required pre-commit checks and test the affected behavior on that snapshot, especially when other edits could mask a failure. Resolve failures without bypassing hooks. If a required check remains blocked, report it and hold the commit.
- **Message.** Follow the repository’s conventions. Otherwise use a concise imperative subject describing the change. Add a body when the motivation, tradeoffs or migration steps would be unclear from the subject.
