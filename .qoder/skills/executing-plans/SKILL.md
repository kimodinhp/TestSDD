---
name: executing-plans
description: Use when an approved tasks.md exists and implementation should happen inline in the current session. Executes tasks in order with TDD, updates checkboxes, commits per task, and stops on blockers or plan deviations.
---

# Executing Plans — 会话内执行

Cheapest mode: one context, implement tasks in order, one fresh review at the end.
(For highest rigor, run the CodeReview subagent after each task group instead.)

## Execution loop (per task)

1. Read the task and re-confirm the exact files involved.
2. **RED**: write the failing test, run it, paste the failure output.
3. **GREEN**: minimal implementation, rerun, paste the pass output.
4. **REFACTOR**: clean up under green tests.
5. Tick the checkbox `[x]` in `tasks.md`.
6. Commit exactly this task's diff (English conventional commit).

## Guardrails

- **No plan, no code**: if tasks.md is missing or unapproved, stop and route to `/propose`.
- **No deviation without artifacts**: if reality differs from the plan, first update `proposal.md` / `design.md` / `tasks.md` / spec deltas, then continue.
- **No scope creep**: unrelated fixes become a new change id, not a silent edit.
- **Blockers**: after 2 failed attempts on the same problem, stop and report evidence + hypotheses; switch to `/debug` for root-cause work.
- **Verification**: after the last task, run `scripts/verify.ps1` and paste the output before claiming completion.

## Exit criteria

- All tasks checked, all tests green, verify script passed.
- Next step: `/review`, then `/verify <id>`, then `/archive <id>`.
