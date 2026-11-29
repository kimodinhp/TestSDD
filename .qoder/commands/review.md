---
description: 代码评审门禁：自审 diff + 按严重级别报告问题，Critical/High 阻断推进
---

调用 `requesting-code-review` 技能。

用户调用时附带的文本视为评审范围（文件/目录/commit）；为空时评审当前未提交变更（`git diff`）。

要求：
1. 自审：完整阅读 diff，运行 `scripts/verify.ps1`，对照 `openspec/changes/<id>/` 产物列出偏差。
2. 检查四遍：规格符合性、正确性（边界/错误处理）、安全性、简洁性。
3. 按 Critical / High / Medium / Low 分级输出，附 file:line 与具体修改建议。
4. Critical/High 未修复前，明确声明"阻断合并/归档"。
5. 可用 Qoder 的 CodeReview 子代理做独立二轮评审。
