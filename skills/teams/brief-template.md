# Brief template

The delegate reads only this brief and the repository. For implementation, fill every section and write "none" where a section truly does not apply. For read-only work (review, diagnosis, research), Context, Task, Definition of done, and Report are enough; add Scope or Constraints only when they say something the task does not.

```markdown
## Context
The user's goal in their own words, and what a good result looks like to them.
The project and the part of it this task touches.
Relevant files, commands, docs, and findings so far, with paths.
Decisions already made with the user, which the delegate must follow.

## Task
One or two sentences: what the delegate must do.

## Scope
In scope: the files, modules, or questions the delegate may work on.
Out of scope: related work the delegate must leave alone, even if it looks worth doing.

## Constraints
Project conventions, tools to use (for example `uv`, the test command), things that must not change.
Leave changes uncommitted. When you meet a choice this brief does not settle: if it changes behaviour a user sees or an interface other code relies on, stop and report it with your recommendation; if it is internal to your change, decide it yourself and list it in the report.
Work through to the definition of done without waiting for approval; the lead, not you, discusses the approach with the user. Put questions and open choices in your report.

## Definition of done
Checkable conditions that together mean the task is complete. The delegate must check each one and report its status.

## Report
What the final answer must contain, in this order.
```

## Every report

Ask for these in every brief, in this order around the task type's own contents:

- **Outcome first.** The report opens with the answer, the outcome, or the most severe finding; the task type's contents follow. For bulky supporting material (full logs, large tables, research notes), give a delegate that may write files an output path in the brief, and have it report the path.
- **Departures from the brief.** Where the delegate did something other than the brief says, and why; "none" if it followed the brief.
- **Lessons.** What blocked the delegate or cost it real time, what it tried, what worked, and what the next person working here should know, one line each; "none" if nothing did.

## Definition of done by task type

Each condition must be one the delegate can check and you can recheck. "The code works" and "the review is thorough" fail that test; "`uv run pytest tests/test_x.py` passes" and "every changed file reviewed" pass it.

- **Implementation.** The behaviour to achieve, stated as observable results; the commands that must pass (tests, lint, build) with their exact invocation; the new tests that must exist and what each one checks; no changes outside scope.
- **Code or design review.** What is under review (diff range, files, design doc) and every item that must be covered; the criteria to judge against (correctness, the spec, project conventions, the stated alternatives); each finding carries evidence (file and line, or a reproduction) and a severity; every finding the delegate can prove is reported, not only the first; a covered item with no findings is reported as such.
- **Diagnosis.** The symptom and how to reproduce it; done means a cause supported by evidence (a failing check that the proposed fix turns passing, a log line, a code path), or a list of the hypotheses ruled out and the evidence for each when the cause is not found.
- **Research.** The exact questions to answer; each answer cites a primary source (official docs, source code, a reproduction you ran); anything unverified is labelled unknown.

## Report by task type

- **Implementation.** Files changed with one line each; every definition-of-done condition with its status and the command output that shows it; internal choices the delegate made on its own; open questions.
- **Review.** Findings ranked by severity, each with evidence, how the delegate confirmed it (ran it, read the code, or inferred it), and a suggested fix; the items covered with no findings.
- **Diagnosis.** The cause and its evidence, or the ruled-out hypotheses; the proposed fix and how to verify it.
- **Research.** Each question with its answer and sources; the unknowns.
