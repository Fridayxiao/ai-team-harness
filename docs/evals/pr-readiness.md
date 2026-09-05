# PR readiness behavioral check

Evaluated on 2026-09-04 using an independent agent with the skill and a small synthetic Python proposal. The evaluator received the specification and candidate files, without a list of intended findings. It could edit only the temporary candidate directory and could not commit or publish.

## Scenario

A new `parse_ids` API must parse comma-separated positive integers, preserve order and duplicates, and reject malformed input with `ValueError`. The proposal contained a pass-through conversion class, a required options dictionary, filtering that silently accepted invalid input, and a broad catch returning an empty list. Its five tests included incorrect expected results and a tautology. The README called the API without the required options.

## Observed result

- The original suite passed all five tests while violating the specification.
- The original README example failed with `TypeError: parse_ids() missing 1 required positional argument: 'options'`.
- The evaluator removed the adapter, options parameter, filtering, and broad catch; retained meaningful validation; corrected tests; and documented executable usage and errors.
- Revised tests run against the original implementation, with an in-memory adapter supplying its required options, produced `FAILED (failures=14)` with `ValueError not raised`. This isolates behavioral defects from the signature change.
- `uv run --no-project python -m unittest -v` passed all five revised test methods, including their subtests.
- Executing the final README shell example produced `[3, 1, 3, 2]`.

No skill changes were needed from this evaluation. The evaluator reported no instruction-induced impediments.

After this evaluation, the skill was shortened from 887 to 455 words while retaining the review criteria. The condensed version passed structural and harness checks; the behavioral exercise was not repeated.

## Verification and limits

The candidate was isolated under `/private/tmp/pr-readiness-eval`; it is temporary evaluation material, not a harness dependency. To repeat the behavioral exercise, recreate the scenario above in an isolated directory and give a fresh agent the skill, specification, and candidate files without this findings report. Run the candidate suite before and after, the README example, and corrected tests against the original behavior. Use `UV_CACHE_DIR` pointing to a writable temporary directory if the default uv cache is blocked.

Validate skill structure with `uv run --no-project --with pyyaml ~/.codex/skills/.system/skill-creator/scripts/quick_validate.py skills/pr-readiness`, and harness integration with `bash scripts/verify-harness.sh` from the harness root.

This checks a single synthetic case, not broad production effectiveness. It does not validate shared-history handling, commit quality in an actual Git workflow, established API compatibility, or a Python version matrix. No commits or PRs were created.
