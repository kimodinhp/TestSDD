---
name: writing-plans
description: Use when a design or OpenSpec proposal is approved and implementation needs a step-by-step plan. Produces bite-sized tasks (2-5 minutes each) with exact file paths, TDD ordering, and verification commands, written into openspec/changes/<id>/tasks.md.
---

# Writing Plans — 可执行计划

A good plan is clear enough for a junior engineer with no project context to follow.

## Inputs

- Approved design (`openspec/changes/<id>/design.md` or chat agreement).
- Existing code and specs relevant to the change.

## Task format (mandatory)

Every task must contain:

1. **Action** — one sentence, imperative.
2. **Files** — exact paths to create/modify (not "somewhere in the UI").
3. **Test first** — the failing test to write before implementation (name + expected failure).
4. **Verify** — the command to run and the expected observable result.

Example:

```markdown
- [ ] 1.1 Add `ThemeToggle` renders in light mode
  - Files: `src/components/ThemeToggle.test.tsx` (new)
  - RED: expect toggle button visible; run `npm test -- ThemeToggle` → fails (component missing)
  - GREEN: create `src/components/ThemeToggle.tsx` minimal render; rerun → passes
  - Commit: `feat: add theme toggle component`
```

## Ordering rules

- Test task precedes its implementation task, always.
- Dependencies first; infrastructure/plumbing before features; features before polish.
- Each task ends in a committable, green state.
- 2–5 minutes per task; split anything bigger.

## Output

- Write/update `openspec/changes/<id>/tasks.md` using checkbox lists.
- Keep YAGNI: no speculative tasks, no "nice to have" extras.
- Stop and ask if an input decision is missing — do not invent requirements.
