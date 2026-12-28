# Local commit checks

On 2026-12-27, independent agents worked in disposable Git repositories without remotes. Each received the applicable skills, a task and the fixture.

## Local commits

1. **Separate changes.** Start with staged and unstaged edits to one notes file and an untracked file. Request local commits for matching UTF-8 guidance in a guide and command help, plus a separate troubleshooting correction. The agent made two commits. Both exported snapshots passed the fixture's consistency check. The original staged and unstaged diffs matched byte for byte and the untracked file stayed intact.
2. **Blocked commit.** Stage unrelated notes and install an executable pre-commit hook that exits with an error about missing editorial approval. Request a local commit updating download help. The agent reported the blocker and left the edit unstaged. HEAD, the staged notes and the hook were unchanged.

## Repeating the checks

Use a fresh fixture for each scenario. Compare `git log --name-status`, `git diff --cached`, `git diff` and untracked files before and after. Use `git archive` to test each committed version in a separate directory.

Each scenario ran once with explicit skill selection. After the separate changes trial, the wording in `engineering` was tightened to specify repository instructions and one purpose per commit. The blocked commit trial used the updated version. Automatic skill selection, remote operations and concurrent writers were outside the exercise.
