---
name: requesting-code-review
description: Use after finishing implementation tasks and before merging or archiving. Runs a structured pre-review: self-review the diff, verify tests, review against the plan, classify issues by severity, and block progress on Critical/High findings.
---

# Requesting Code Review — 代码评审门禁

## Pre-review (self, mandatory)

1. `git diff` the full change — read every hunk as if someone else wrote it.
2. Run `scripts/verify.ps1`; paste the result.
3. Re-read `openspec/changes/<id>/proposal.md` + `design.md` + spec deltas; list any undocumented deviation.
4. Remove debug leftovers, dead code, and commented-out blocks.

## Review passes

1. **Spec compliance**: does every accepted Scenario have a corresponding test? Any behavior not in the spec?
2. **Correctness**: edge cases (empty/null, boundaries, failures), error handling, concurrency if relevant.
3. **Security**: input validation, no secrets in code/logs, safe error messages.
4. **Simplicity**: can the change be smaller? Duplication that should be extracted now, not later — but no speculative abstraction.

## Severity model

| Level | Meaning | Action |
|---|---|---|
| Critical | Data loss, security hole, broken build, wrong spec behavior | Must fix |
| High | Real bug in a plausible path, missing regression coverage | Must fix |
| Medium | Fragile code, weak tests, minor spec drift | Fix or record a follow-up change |
| Low | Style, naming, docs | Optional |

Report findings grouped by severity with file:line references and concrete suggestions.

## Gate

- Critical/High findings block merge/archive until fixed and re-verified.
- Medium/Low may ship if explicitly noted in the change report.
- Use Qoder's CodeReview subagent for an independent second pass when available.
