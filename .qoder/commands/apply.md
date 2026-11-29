---
description: 按已批准的 tasks.md 逐项实施变更（TDD + 每任务提交 + 证据）
---

调用 `openspec-apply-change` 技能（内部衔接 `executing-plans` 与 `test-driven-development`）。

用户调用时附带的文本视为 change-id；若为空且仓库中仅有一个在途变更，直接用该变更；存在多个时先让用户选择。

前置检查：
1. `openspec/changes/<id>/` 产物齐全；
2. 对话中已有用户对该提案的明确批准（不确定就先问）；
3. 基线验证通过（`scripts/verify.ps1`）。

执行要求：
- 严格按 tasks.md 顺序，RED → GREEN → REFACTOR，完成一项勾选一项；
- 每个任务完成即提交；偏离计划时先更新产物再继续；
- 全部完成后总结任务、证据、偏差与后续步骤，提示进入 `/review` 与 `/verify`。
