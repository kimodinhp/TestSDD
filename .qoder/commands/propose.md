---
description: 创建 OpenSpec 变更提案（proposal/design/tasks/spec 增量），完成后等待人工评审
---

调用 `openspec-propose` 技能。

用户调用时附带的文本视为变更 ID 或需求描述：
- 若提供的是 kebab-case ID（如 `add-dark-mode`），直接使用；
- 若提供的是自然语言需求，先推导一个合适的 change-id 并告知用户。

要求：
1. 遵循 `openspec/config.yaml` 的 context 与 rules。
2. 在 `openspec/changes/<change-id>/` 生成 proposal.md、design.md、tasks.md、specs/<domain>/spec.md。
3. 自检：Non-goals 存在、每个 Requirement ≥1 个 Scenario、每个任务含文件路径与验证命令。
4. 完成后停止并请求用户评审；未获确认不得实施。
