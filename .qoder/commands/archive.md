---
description: 归档已验收的变更：同步 spec 增量到 openspec/specs/，移入 archive 并写报告（需用户确认）
---

调用 `openspec-archive-change` 与 `finishing-a-development-branch` 技能。

用户调用时附带的文本视为 change-id；为空时按当前在途变更处理。

硬性门禁：
1. `/verify` 结论为 PASS、tasks.md 全部勾选、`scripts/verify.ps1` 通过；
2. **必须获得用户明确确认后才能执行归档**，未确认只输出归档计划。

执行步骤：
1. 将 `openspec/changes/<id>/specs/<domain>/spec.md` 增量（ADDED/MODIFIED/REMOVED）同步进 `openspec/specs/<domain>/spec.md`；
2. 将变更目录移至 `openspec/changes/archive/YYYY-MM-DD-<id>/`；
3. 在 `docs/reports/` 写变更报告；
4. 汇报：交付内容、规格变更位置、后续变更建议。
