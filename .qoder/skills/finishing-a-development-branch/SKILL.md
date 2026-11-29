---
name: finishing-a-development-branch
description: Use when all tasks of a change are complete and verified. Runs final verification, allows syncing specs and archiving the OpenSpec change, then presents merge/PR/keep/discard options and cleans up the branch or worktree.
---

# Finishing a Development Branch — 开发收尾

## Pre-conditions

- All `tasks.md` checkboxes ticked; `/review` has no Critical/High findings; `/verify <id>` passed.
- Final `scripts/verify.ps1` run is green (paste output).

## Steps

1. **Final verification** — full test suite + verify script; confirm the diff is exactly the change.
2. **Sync specs** — apply spec deltas into `openspec/specs/<domain>/spec.md` (ADDED/MODIFIED/REMOVED), then archive:
   - Move `openspec/changes/<id>/` → `openspec/changes/archive/YYYY-MM-DD-<id>/`
   - Confirm with the user before archiving (hard gate).
3. **Report** — write `docs/reports/YYYY-MM-DD-<id>.md`: outcome, evidence, follow-ups.
4. **Present options** (let the user choose, never decide alone):
   - Merge to `main` (squash or per-task commits as agreed)
   - Open a PR (push feature branch; write a summary body from proposal + report)
   - Keep the branch for later
   - Discard (only with explicit confirmation; requires deleting the worktree/branch)
5. **Cleanup** — remove worktree if used; delete merged branch; leave main clean and green.

## Never

- Archive or delete a change without explicit user confirmation.
- Merge with failing tests or unresolved Critical/High review findings.
- Force-push or rewrite shared history.
