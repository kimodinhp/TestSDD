---
name: openspec-propose
description: Use when the user requests a new feature, behavior change, or refactor that needs an OpenSpec change. Creates openspec/changes/<change-id>/ with proposal.md, design.md, tasks.md, and spec deltas, following openspec/config.yaml rules, then stops for human review. Never implement code in this skill.
---

# OpenSpec Propose — 变更提案

Create the full artifact set, then **stop and request review**. No implementation.

## Steps

1. **Resolve change id**: kebab-case, e.g. `add-dark-mode`. Verify it does not exist in `openspec/changes/` (including `archive/`).
2. **Load context**: read `openspec/config.yaml` (context + rules) and the affected `openspec/specs/<domain>/spec.md`.
3. **Create folder** `openspec/changes/<change-id>/` with four artifacts:

### proposal.md

```markdown
# Change: <title>

## Why
...problem, current pain, 2-4 sentences.

## What Changes
- ...bullets scoped to this change

## Impact
- Affected specs: `specs/<domain>`（新增/修改/删除）
- Affected code: 预计文件/模块
- Breaking changes: 有/无，说明

## Non-goals
- ...本次明确不做的事
```

### design.md

```markdown
# Design: <title>

## Approach
选定方案（如何实现，关键决策）

## Alternatives Considered
- 备选 A / B —— 否决原因

## Risks & Rollback
- 风险 → 缓解措施 → 回滚方式

## Dependencies
新增依赖及必要性（无则写 None）
```

### tasks.md

Checkbox list, 2–5 min per task, TDD order, exact paths + verify commands:

```markdown
## 1. <group>
- [ ] 1.1 <RED: 写失败测试> — Files: <path>；Verify: `<cmd>` 预期失败
- [ ] 1.2 <GREEN: 最小实现> — Files: <path>；Verify: `<cmd>` 预期通过
- [ ] 1.3 <提交> — Commit: `feat: ...`
```

### specs/<domain>/spec.md（规格增量）

```markdown
## ADDED Requirements

### Requirement: <name>
系统 SHALL ...

#### Scenario: <name>
- **WHEN** ...
- **THEN** ...

## MODIFIED Requirements
（完整写出修改后的 Requirement）

## REMOVED Requirements
### Requirement: <name>
**Reason**: ...
```

4. **Self-check** against config rules: Non-goals 存在、Scenario ≥1/Requirement、任务含路径与验证命令。
5. **Validate (optional)**: if `openspec` CLI is available, run `openspec validate <change-id>`; otherwise do the checklist manually.
6. **Stop**: summarize artifacts and explicitly ask the user to review. Do not write implementation code.

## Hard rules

- One change = one concern; split oversized requests and order by dependency.
- Proposal unapproved → never apply.
