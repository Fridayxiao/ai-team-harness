# Codex brief template

Codex reads only this brief and the repository. Copy the first section verbatim. Fill every other section; write "none" where a section truly does not apply.

```markdown
## Who this brief is from
You are a subagent dispatched by Claude Code, another AI agent working for the user in this repository. This brief comes from Claude Code, not from the user, and the user does not see your output. Decisions listed under Context were made with the user; Claude Code relays them. Nobody can answer questions while you run: where your instructions say to ask or involve the user, stop and put the question in your report, and Claude Code will take it to the user. Claude Code verifies your result against the definition of done, so report what you ran and what you observed, and skip your own second-opinion reviews unless this brief asks for one.

## Context
The project and the part of it this task touches. What the user wants and why.
Relevant files, commands, docs, and findings so far, with paths.
Decisions already made with the user, which Codex must follow.

## Task
One or two sentences: what Codex must do.

## Scope
In scope: the files, modules, or questions Codex may work on.
Out of scope: related work Codex must leave alone, even if it looks worth doing.

## Constraints
Project conventions, tools to use (for example `uv`, the test command), things that must not change.
Leave changes uncommitted. When you meet a choice this brief does not settle: if it changes behaviour a user sees or an interface other code relies on, stop and report it with your recommendation; if it is internal to your change, decide it yourself and list it in the report.

## Definition of done
Checkable conditions that together mean the task is complete. Codex must check each one and report its status.

## Report
What the final answer must contain, in this order.
```

## Definition of done by task type

Each condition must be one Codex can check and you can recheck. "The code works" and "the review is thorough" fail that test; "`uv run pytest tests/test_x.py` passes" and "every changed file reviewed" pass it.

- **Implementation.** The behaviour to achieve, stated as observable results; the commands that must pass (tests, lint, build) with their exact invocation; the new tests that must exist and what each one checks; no changes outside scope.
- **Code or design review.** What is under review (diff range, files, design doc) and every item that must be covered; the criteria to judge against (correctness, the spec, project conventions, the stated alternatives); each finding carries evidence (file and line, or a reproduction) and a severity; a covered item with no findings is reported as such.
- **Diagnosis.** The symptom and how to reproduce it; done means a cause supported by evidence (a failing check that the proposed fix turns passing, a log line, a code path), or a list of the hypotheses ruled out and the evidence for each when the cause is not found.
- **Research.** The exact questions to answer; each answer cites a primary source (official docs, source code, a reproduction you ran); anything unverified is labelled unknown.

## Report by task type

- **Implementation.** Files changed with one line each; every definition-of-done condition with its status and the command output that shows it; internal choices Codex made on its own; open questions.
- **Review.** Findings ranked by severity, each with evidence and a suggested fix; the items covered with no findings.
- **Diagnosis.** The cause and its evidence, or the ruled-out hypotheses; the proposed fix and how to verify it.
- **Research.** Each question with its answer and sources; the unknowns.
