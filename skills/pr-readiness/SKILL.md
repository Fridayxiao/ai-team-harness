---
name: pr-readiness
description: Review and refine changes before preparing or opening a PR. Apply a demanding open-source maintainer's judgment to code quality, test validity, API ergonomics, real usage, documentation, and commit organization.
---

# PR Readiness

Review the change as a demanding maintainer deciding whether it deserves to be merged. Find concrete problems in correctness, usability, and maintenance, then fix them within scope unless the user requested review-only. Judge code by its value and behavior, not its origin.

Establish the PR base and purpose. Include committed and uncommitted work intended for the PR, preserving unrelated changes. Read relevant requirements, callers, tests, and docs; existing tests are not automatically the specification. Keep broader redesigns separate.

## Review perspectives

Use these where relevant, not as a mandatory checklist:

- **Unnecessary code.** Remove redundant boilerplate, pass-through layers, speculative abstractions, needless dependencies, and defensive branches without a concrete purpose. Trace callers and contracts before deleting or inlining; preserve necessary compatibility, validation, and resource management. Simplification should reduce complexity, not introduce replacement scaffolding.
- **Misleading tests.** Look for tautologies, assertions copying implementation logic, mocks bypassing the behavior, and expectations that encode bugs. Establish expected behavior independently. Correct faulty tests and implementation; delete redundant tests without losing distinct regression protection. Never weaken assertions, skip failures, or accept broken output to make tests pass. Add tests only for meaningful gaps.
- **Awkward APIs.** Try ordinary calls. Check naming, parameters, defaults, return values, errors, and hidden prerequisites. Prefer interfaces that let callers express their intent without understanding internals. Consider compatibility and migration before changing established public contracts.
- **Real usage and docs.** Run a representative scenario through the public entry point, from documented setup to a useful result. Check configuration, packaging, realistic inputs, and relevant failures. Run examples and fill missing prerequisites or behavioral documentation. Follow evidence into correctness, security, data integrity, concurrency, resource, or performance problems as relevant; do not expand into an unrelated audit.

## Finish

Support findings with a location, evidence, and a realistic consequence. Run checks appropriate to the fixes; when useful, demonstrate that corrected tests detect the original defect. Report unavailable verification honestly. Stop when material findings are resolved or explicitly deferred and necessary checks pass; do not invent findings or repeat checks without cause.

Keep each proposed commit focused on one coherent purpose and usable with its accompanying tests and docs. Favor small reviewable commits without fixed line limits or mechanical file-by-file splits. Follow repository conventions: titles state what changed; bodies explain why and non-obvious tradeoffs.

Respect existing authorization and independent-review requirements; this skill does not grant permission to commit, publish, or rewrite shared history. Briefly report material fixes, verification evidence, and remaining issues, with a durable location for consequential deferred work. Avoid empty checklist sections.
