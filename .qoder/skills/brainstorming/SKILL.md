---
name: brainstorming
description: Use before building anything new or ambiguous. Draws out the user's real intent through questions, plays understanding back, and produces an agreed design before any plan or code exists. Activates on vague feature requests, "I want to add X", or unclear requirements.
---

# Brainstorming — 意图澄清

Purpose: turn a vague request into an agreed design. No code, no plan, no file edits until the user signs off.

## When to use

- New feature or project starting point.
- User is unsure what they want, or the request hides decisions (scope, UX, tech choices).
- Requirements conflict or are missing edge cases.

## Process

1. **Restate** the goal in one or two sentences and ask "correct?" — invite correction early.
2. **Ask one question at a time**, prefer concrete choices over open questions:
   - Who is this for and what problem does it solve?
   - What is the smallest version worth shipping?
   - What must NOT change?
3. **Inspect the codebase and `openspec/specs/`** before proposing anything — ground options in real constraints.
4. **Present 2–3 approaches** with tradeoffs (effort, risk, reversibility). Recommend one and say why.
5. **Play it back**: a compact design summary the user can approve or amend.

## Exit criteria

- User agrees on goal, scope, non-goals, and the chosen approach.
- Suggested next step: `/propose <change-id>` (do not implement directly).

## Anti-patterns

- Jumping straight to implementation or a task list.
- Asking a wall of questions at once.
- Designing beyond the agreed scope.
