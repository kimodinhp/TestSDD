---
name: openspec-verify-change
description: Use after implementation to check that the delivered code actually matches the OpenSpec artifacts. Verifies task completion, scenario-to-test coverage, spec delta accuracy, and undocumented deviations; produces an evidence report with a PASS/FAIL verdict.
---

# OpenSpec Verify — 实现与规范一致性验收

Complements `verification-before-completion` (which checks code health); this skill checks **plan vs reality**.

## Checklist

1. **Tasks**: every item in `tasks.md` is `[x]`; no skipped/renamed tasks without recorded reason.
2. **Scenario → test coverage**: for each Scenario in the change's spec deltas, name the test that proves it. Missing test = FAIL.
3. **Spec delta accuracy**: implemented behavior matches WHAT was promised (SHALL clauses); no extra behavior beyond spec.
4. **Deviation log**: any difference between plan and implementation is documented in the artifacts (not only in chat).
5. **Evidence**: run `scripts/verify.ps1` + relevant suites now; paste key output.
6. **Config rules**: `openspec/config.yaml` operations guidance respected (tasks ticked, commits per task).

## Verdict

- **PASS**: all above true → ready for `/archive` (with user confirmation).
- **FAIL**: list each gap as `artifact ↔ code` mismatch with file references, and the smallest fix.
  Do not archive on FAIL; route fixes back through `/apply`.

## Report template

```markdown
# Verify: <change-id>
Verdict: PASS | FAIL
- Tasks: 12/12 ticked
- Scenarios: 5/5 covered (test names listed)
- Verify script: PASS
- Deviations: none | list
- Follow-ups: ...
```
