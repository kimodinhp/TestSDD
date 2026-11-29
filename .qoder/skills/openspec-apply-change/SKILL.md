---
name: openspec-apply-change
description: Use when the user approves an OpenSpec change and wants it implemented. Executes tasks.md in order with strict TDD, ticks checkboxes, commits per task, and requires plan-first updates when reality diverges. Chains with executing-plans and test-driven-development skills.
---

# OpenSpec Apply — 实施变更

## Pre-checks (all required)

1. Change folder exists: `openspec/changes/<id>/` with proposal, design, tasks, spec deltas.
2. User has explicitly approved the proposal (check conversation; if unclear, ask).
3. Baseline verification: `scripts/verify.ps1` green. (Consider `using-git-worktrees` for isolation.)

## Execution

Follow `executing-plans` + `test-driven-development` skills. Per task:

- Complete tasks strictly in order; do not reorder silently.
- RED → paste failure; GREEN → paste pass; REFACTOR → keep green.
- Tick `- [x]` in `tasks.md` immediately after the task verifies.
- Commit per task: `feat|fix|test|docs: <task summary>`.

## When reality diverges from plan

1. Stop coding.
2. Update the artifact first: `proposal.md` / `design.md` / `tasks.md` / spec delta.
3. Tell the user what changed and why.
4. Resume only after the updated plan makes sense.

## Completion

- All tasks checked, `scripts/verify.ps1` green (paste output).
- Summarize: tasks done, evidence, deviations, follow-ups.
- Next: `/review` → `/verify <id>` → `/archive <id>`. Do not archive without user confirmation.

## Never

- Implement before approval; skip RED; edit `openspec/specs/` directly (only archive syncs specs).
