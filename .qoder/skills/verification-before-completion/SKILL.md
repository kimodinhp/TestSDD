---
name: verification-before-completion
description: Use before claiming any task is done, fixed, or passing. Demands fresh command output as evidence - tests run, build passes, original symptom gone - before the word "done" is used. Applies to every task, including small ones.
---

# Verification Before Completion

Evidence over claims. "Looks right" is not verification.

## Checklist (all must be true)

1. **Tests executed now**, not earlier: relevant suite + full suite; output pasted.
2. **Build/lint clean** if the project has them: `scripts/verify.ps1` passed.
3. **Original symptom gone**: for bug work, rerun the reproduction steps from Phase 1 of debugging.
4. **No regressions**: previously passing tests still pass.
5. **Spec match**: implementation matches `openspec/changes/<id>/tasks.md` and spec deltas; checkboxes ticked.
6. **Scope check**: diff contains only intended files; no debug leftovers (`console.log`, `TODO`, commented code).

## Reporting format

State: what was verified, the exact commands, and key output lines.

```
Verified:
- `npm test` → 42 passed, 0 failed
- `scripts/verify.ps1` → PASS (node toolchain)
- Repro "GET /login → 401" no longer occurs (manual + regression test login.spec.ts)
```

## If verification fails

Do not soften the claim. Report: what failed, the output, current hypothesis, next step. A failed verification is information, not a failure to hide.

## Anti-patterns

- "Should work now", "I believe this fixes it", "tests probably pass".
- Claiming done after only the happy-path test.
- Skipping verification because the change is "small".
