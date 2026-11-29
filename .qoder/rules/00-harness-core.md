---
description: 项目总门禁：规范先行、测试先行、证据式验证、变更归档。所有请求适用。
trigger: always_on
---

# Harness 核心门禁

本项目遵循 Harness + OpenSpec + Superpowers 三层体系，详见根目录 `AGENTS.md`。

## 不可协商的规则

1. **规范先行**：功能级代码（新能力 / 行为变更 / 重构）必须先在 `openspec/changes/<change-id>/` 有提案并通过用户确认。琐碎修改（错别字、单行配置）可豁免，但必须说明豁免理由。
2. **测试先行**：写实现前必须先提交失败测试。禁止后补测试、禁止删除失败测试来"变绿"。
3. **证据说话**：宣称"完成/修复"前必须运行测试或 `scripts/verify.ps1` 并在回复中给出输出。禁止"理论上可以"。
4. **技能触发**：任务开始前检查 `.qoder/skills/` 是否有匹配技能（propose/apply/TDD/debugging/verify/review 等），匹配则必须遵循。
5. **最小改动**：只改任务需要的文件；不做顺手重构、不引入未批准依赖。
6. **归档需确认**：执行 `/archive`、删除变更目录、改写 `openspec/specs/` 前必须获得用户确认。

## 工作流路由

- 想法不清 → `/explore`（只读分析，不写代码）
- 新需求 / 变更 → `/propose` → `/apply` → `/review` → `/verify` → `/archive`
- Bug → `/debug`（四阶段根因排查 + 回归测试）
- 纯问答 → 直接回答，不动文件
