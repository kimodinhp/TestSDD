---
description: 验收变更：实现与 OpenSpec 产物一致性检查，输出 PASS/FAIL 证据报告
---

调用 `openspec-verify-change` 与 `verification-before-completion` 技能。

用户调用时附带的文本视为 change-id；为空时按当前在途变更处理。

检查项：
1. tasks.md 全部勾选；
2. 每个 Scenario 都有对应测试证明（列出测试名）；
3. 实现行为与 spec 增量一致，无未文档化的额外行为；
4. 实际运行 `scripts/verify.ps1` 与相关测试，粘贴关键输出；
5. 偏离项是否已记录在产物中。

输出：PASS / FAIL 判定 + 证据报告（FAIL 时给出最小修复建议，并退回 `/apply`）。
