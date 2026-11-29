---
description: 当用户提出新功能、行为变更、重构或跨文件改动，需要创建/更新 OpenSpec 变更提案时应用。
trigger: model_decision
---

# OpenSpec 规范驱动工作流

## 何时应用

- 用户描述一个新功能、行为变更、架构调整、跨多文件的改动。
- 用户说"改一下……""加一个……""重构……"且不是单行/错别字级修改。
- 已有 change 需要修订（update-change）、验收（verify）或归档（archive）。

## 工作流

1. **探索**：不确定需求边界时，先读代码与 `openspec/specs/`，给出方案对比，不写代码。
2. **提案**：创建 `openspec/changes/<kebab-case-id>/`：
   - `proposal.md`：Why / What Changes / Impact / Non-goals / 受影响 spec 域
   - `design.md`：方案、至少一个被否决备选、风险与回滚
   - `tasks.md`：2-5 分钟粒度、含文件路径与验证命令、TDD 顺序
   - `specs/<domain>/spec.md`：ADDED / MODIFIED / REMOVED Requirements，每条带 Scenario（WHEN/THEN）
3. **等待确认**：提案完成后停止，明确请用户评审；未确认不得进入实施。
4. **实施**：用户确认后按 tasks.md 逐项执行，勾选 `[x]`，每项完成即提交。
5. **验收与归档**：`/review`、`/verify` 通过后，经用户确认再 `/archive`。

## 硬性约束

- Requirement 用 SHALL 表述；每个 Requirement 至少一个可测试 Scenario。
- 一个 change 只做一件事；过大需求拆分为多个 change。
- 实施偏离计划时，先更新 change 产物，再继续代码。
- 归档目录命名 `YYYY-MM-DD-<change-id>`；归档前增量必须已同步到 `openspec/specs/`。
