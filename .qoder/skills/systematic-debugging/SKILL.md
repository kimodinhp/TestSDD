---
name: systematic-debugging
description: Use when something is broken: failing tests, runtime errors, unexpected behavior, intermittent bugs. A four-phase root-cause process - reproduce, trace to root cause, fix with a regression test, verify and defend against recurrence. No shotgun debugging.
---

# Systematic Debugging — 四阶段根因排查

Process over guessing. One variable at a time.

## Phase 1 — Reproduce & observe

- Get a deterministic reproduction (command, inputs, environment). Paste the actual error.
- Read the full error/stack trace before touching code. Note line numbers.
- If not reproducible, add instrumentation/logging first; do not "fix by intuition".

## Phase 2 — Trace to root cause

- Form one hypothesis at a time: "X fails because Y".
- Verify with evidence (log, breakpoint, targeted test), not reasoning alone.
- Walk the call path from symptom back to origin; check recent diffs (`git log -p`).
- Only proceed when the root cause is stated in one sentence that the evidence supports.

## Phase 3 — Fix with a regression test

- First write a failing test that reproduces the bug (RED).
- Apply the **minimal** fix. No opportunistic refactors.
- Run the regression test and the full relevant suite (GREEN). Paste outputs.

## Phase 4 — Verify & defend

- Remove instrumentation; rerun affected tests plus `scripts/verify.ps1`.
- Add defense-in-depth where cheap: input validation, guard clause, better error message.
- Report: root cause / fix / evidence / what prevents recurrence.

## Anti-patterns

- Changing multiple things at once ("it works now" without knowing why).
- Returning null/empty to make an error disappear.
- Fixing the symptom (suppressing the exception) instead of the cause.
