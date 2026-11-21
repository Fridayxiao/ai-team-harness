# Matt skills sync audit — 2026-10-24

The initial sync covered only the 20 existing Matt skills from [3cca18b368ae95cdbdebbff572ccafa662551015](https://github.com/mattpocock/skills/commit/3cca18b368ae95cdbdebbff572ccafa662551015) to [5beb35b040e3de97e54fa9e386d7e42d15c295c2](https://github.com/mattpocock/skills/commit/5beb35b040e3de97e54fa9e386d7e42d15c295c2) (2026-10-19). Fourteen changed; six were unchanged. That stage retained 34 active skill directories. The user then approved three additions from the same commit: `pr`, `implement-spec`, and `retro`. The Matt selection now totals 23 skills and the harness totals 37 active skills. Other sources and the two 2026-10-24 archives were preserved.

## Synced changes

- Updated: `code-review`, `codebase-design`, `diagnosing-bugs`, `domain-modeling`, `grilling`, `handoff`, `implement`, `improve-codebase-architecture`, `setup-matt-pocock-skills`, `tdd`, `teach`, `to-tickets`, `wayfinder`, `wait-what`.
- Unchanged: `grill-with-docs`, `prototype`, `research`, `to-spec`, `to-questionnaire`, `writing-for-agents`.
- Upstream now uses `GLOSSARY.md` / `GLOSSARY-MAP.md`; `domain-modeling/CONTEXT-FORMAT.md` became `GLOSSARY-FORMAT.md`. No project domain files were migrated.
- Other changes refine code review and test execution, issue-tracker commands and relationships, wayfinder labels and research branches, handoff paths, and teaching/question wording.
- Complete upstream bodies, resources, and `agents/openai.yaml` were retained. Only `disable-model-invocation` and `argument-hint` were removed from `SKILL.md` frontmatter, following the existing Codex compatibility policy.

## Approved additions and unselected items

| Upstream change | Local action |
|---|---|
| New: `pr` | Added to the harness with user approval; default automatic invocation retained, including `CREDITS.md` and credit metadata. |
| Promoted to `engineering`: `implement-spec`, `retro` | Added to the harness with user approval; explicit-only invocation retained. |
| New: `in-progress/chief-of-staff` | Not selected; remains uninstalled. |
| Removed: `resolving-merge-conflicts` | Was not installed; no local deletion. |

Previously unselected `grill-me`, `ask-matt`, `wizard`, and `triage`, plus other non-promoted skills, remain uninstalled. Future skill additions and removals require the user's decision.

## Initial sync verification and installation

- Compared every relative file path and normalized SHA-256 against the fixed upstream commit: all 60 files across 20 skills matched. Normalization removes only the two frontmatter fields above.
- The active skill-directory set remained unchanged. The 14 other-source skills and existing archives matched their pre-sync snapshots.
- All 20 skills passed `skill-creator`'s `quick_validate.py`. All 20 `agents/openai.yaml` files parsed with PyYAML; interface values and invocation-policy types were valid and unchanged from upstream.
- `git diff --check` passed. `bash scripts/verify-harness.sh` reported `harness ok: 34 skills, 16 archived artifacts, 7 agents`.

Global installation completed on 2026-10-24: 14 existing skills updated through 19 file writes and removal of the old domain template. Their previous versions were fully backed up under `~/.agents/skills-backups/2026-10-24-matt-5beb35b/`.

Post-install checks confirmed that all 20 selected skills match the harness in file hashes and permissions. The installed skill-directory set and other personal skills remained unchanged. `~/.claude/skills` links to `~/.agents/skills`, so Claude shares the updates. `agent-groupchat` remains archived. No new skills were installed during that initial sync.

## Addition verification

- All seven files in the three approved skill directories match the normalized fixed upstream commit in relative paths, SHA-256 hashes, and permissions. Only the two documented Claude-only frontmatter fields were removed.
- All three additions passed `skill-creator`'s `quick_validate.py` and metadata parsing. `pr` retains default automatic invocation; `implement-spec` and `retro` retain `allow_implicit_invocation: false`.
- The previous 34 skill directories, all archives, and the generic installer are unchanged. Only the three approved skill directories were added.
- `bash -n scripts/verify-harness.sh` and `git diff --check` passed. `bash scripts/verify-harness.sh` reported `harness ok: 37 skills, 16 archived artifacts, 7 agents`.

Global installation of `pr`, `implement-spec`, and `retro` completed on 2026-10-24. All seven installed files match the normalized upstream and harness in hashes and permissions. The shared directory now contains 37 skills; the 125 existing personal skill files are unchanged in hashes and permissions. Claude shares the installed versions through the `~/.claude/skills` symlink to `~/.agents/skills`. `chief-of-staff` remains uninstalled and `agent-groupchat` remains archived.

This validates source synchronization, installation, and metadata, not the skills' behavior on live tasks. No skills or upstream installers were executed for the additions.
