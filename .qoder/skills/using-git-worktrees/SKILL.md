---
name: using-git-worktrees
description: Use when starting implementation of an approved change and isolation from the current working tree is desired. Creates a dedicated worktree on a feature branch, establishes a clean test baseline, and keeps main untouched until the change is reviewed and verified.
---

# Using Git Worktrees — 变更隔离

Isolate each change so experiments and half-done work never pollute the main checkout.

## When to use

- A change spans multiple tasks/sessions, or you want parallel agents on different changes.
- The main working tree has unrelated uncommitted work.
- Skip only for trivial single-commit edits.

## Setup

```powershell
# from the repository root
git worktree add ..\TestSDD-<change-id> -b feature/<change-id>
cd ..\TestSDD-<change-id>
# establish the baseline before writing anything
powershell -ExecutionPolicy Bypass -File scripts/verify.ps1
```

- Baseline must be **green** before the first task; if it is red, fix that first (separate change).
- `openspec/` changes live on the feature branch too — they merge together with code.

## During work

- One change per worktree; commit per task.
- Keep `main` clean; never switch branches inside the worktree.

## Cleanup (after finishing-a-development-branch)

```powershell
git worktree remove ..\TestSDD-<change-id>
git branch -d feature/<change-id>   # only after merge or discard
```

## Notes

- Worktrees share the same repository history; no re-clone needed.
- If the environment cannot create worktrees (sandbox limits), work on a branch in place and say so explicitly.
