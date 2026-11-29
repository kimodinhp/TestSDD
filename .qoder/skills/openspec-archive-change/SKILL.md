---
name: openspec-archive-change
description: Use only after /verify passes and the user explicitly confirms archiving. Syncs the change's spec deltas into openspec/specs/ as the new source of truth, moves the change folder to openspec/changes/archive/YYYY-MM-DD-<id>/, and writes a change report.
---

# OpenSpec Archive — 归档变更

**Hard gate: never archive without explicit user confirmation.**

## Pre-conditions

- `/verify <id>` verdict is PASS; `scripts/verify.ps1` green.
- All `tasks.md` items checked.

## Steps

1. **Sync specs** — for each `openspec/changes/<id>/specs/<domain>/spec.md` delta:
   - `ADDED` → append Requirement blocks into `openspec/specs/<domain>/spec.md` (create the domain file with `# <domain> Specification` header if absent).
   - `MODIFIED` → replace the existing Requirement block with the new full version.
   - `REMOVED` → delete the Requirement block from the domain spec.
   - Keep Requirement/Scenario formatting intact; do not renumber unrelated content.
2. **Archive** — move the whole change folder:
   ```powershell
   Move-Item openspec\changes\<id> openspec\changes\archive\$(Get-Date -Format 'yyyy-MM-dd')-<id>
   ```
   (If `openspec` CLI is installed: `openspec archive <id>`.)
3. **Report** — write `docs/reports/YYYY-MM-DD-<id>.md` from the template in `docs/reports/README.md`.
4. **Sanity check** — re-read the updated domain spec; confirm no duplicated or missing Requirements; `git status` shows only expected files.
5. Summarize to the user: what shipped, where it lives, follow-up changes created.

## Never

- Archive a FAILed change, or one whose specs were never synced.
- Rewrite unrelated specs "while here" — that requires its own change.
- Reuse an archived change id.
