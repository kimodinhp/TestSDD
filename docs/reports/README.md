# docs/reports — 持久化报告

Harness 要求"可追溯"：重要的会话结果、修复过程、变更交付都要落盘，而不是只留在聊天记录里。

## 何时写报告

| 场景 | 命名 |
|---|---|
| 变更归档时（由 `/archive` 触发） | `YYYY-MM-DD-<change-id>.md` |
| 复杂 Bug 修复（由 `/debug` 收尾） | `YYYY-MM-DD-fix-<slug>.md` |
| 架构级决策 / 事故复盘 | `YYYY-MM-DD-<topic>.md` |

## 模板

```markdown
# <change-id / topic>

- 日期: YYYY-MM-DD
- 类型: change | fix | decision | incident
- 关联: openspec/changes/archive/YYYY-MM-DD-<id>/（如适用）

## 结果（Outcome）
一两句话说明交付了什么、现在系统行为如何。

## 证据（Evidence）
- 测试: `<命令>` → X passed / 0 failed
- 验证: `scripts/verify.ps1` → PASS
- 其他: 手工验证步骤与结果

## 关键决策（Decisions）
- 选了什么、否决了什么、为什么

## 偏差与后续（Deviations & Follow-ups）
- 与计划的差异；遗留问题；建议的新 change-id
```

## 规则

- 报告是"事实记录"，不是过程流水账；保留证据命令与关键输出。
- 不粘贴完整日志，只保留能复现结论的关键行。
- 后续事项要给出可执行的下一步（新 change-id 或明确的责任边界）。
