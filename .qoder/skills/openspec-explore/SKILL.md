---
name: openspec-explore
description: Use when the user wants to think through an idea before committing to a change - "how should we do X", "I'm not sure yet", exploring options. Read-only: inspects code and openspec/specs/, weighs approaches, recommends one. Writes no code and creates no change folder.
---

# OpenSpec Explore — 无风险探索

Thinking partner mode. Zero commits, zero file edits, zero pressure.

## Process

1. Clarify the question in one sentence; confirm with the user.
2. Read the relevant code and `openspec/specs/` — ground every option in what exists today.
3. Present **2–3 viable approaches**, each with:
   - How it works (2–3 lines)
   - Cost / effort, risk, reversibility
   - Impact on existing specs
4. Recommend one, with the decisive reason.
5. If the idea graduates, propose a change id and hand off to `/propose <change-id>`.

## Output shape

```
现状：……
方案 A: …（代价/风险）
方案 B: …（代价/风险）
方案 C: …（如适用）
推荐：B —— 原因……
建议变更 ID：add-xxx；确认后运行 /propose add-xxx
```

## Boundaries

- Do not create files, even a proposal — that is `/propose`'s job.
- Do not invent requirements; list open questions explicitly.
- Keep it short enough to read in one screen per option.
