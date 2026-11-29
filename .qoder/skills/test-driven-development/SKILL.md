---
name: test-driven-development
description: Use during any implementation task. Enforces strict RED-GREEN-REFACTOR - failing test first, watch it fail, minimal code, watch it pass, refactor, commit. Implementation written before its tests must be deleted and redone.
---

# Test-Driven Development

Non-negotiable for logic-bearing code. Config/docs/formatting changes are exempt but still need `scripts/verify.ps1`.

## The cycle

1. **RED** — write the smallest failing test for the next behavior.
   - Run it. Paste the failure. If it passes immediately, the test is wrong or the behavior already exists.
2. **GREEN** — write the minimal implementation to pass.
   - No extra features, no premature abstraction.
   - Run the test again. Paste the pass.
3. **REFACTOR** — improve names/structure with tests green.
   - Rerun after each refactor.
4. **COMMIT** — one task, one commit (`feat:` / `fix:` / `test:` …).

## Test quality bar

- One behavior per test; name states the behavior, not the method.
- Tests are deterministic: no sleeps, no real network/clock when avoidable.
- Assert observable outcomes, not internals.
- A bug fix starts with a failing regression test that reproduces the bug.

## Anti-patterns (refuse these)

- Writing implementation then back-filling tests.
- Deleting/skipping/weakening failing tests to "get green".
- Asserting nothing meaningful ("expect(true)").
- Mocking everything — if the test can't fail for a real reason, it proves nothing.

## Evidence rule

Every RED and GREEN step's command output must appear in the reply. No output, no credit.
