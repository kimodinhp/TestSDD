# AGENTS.md — AI Coding Harness 总纲

> 本文件是本项目所有 AI 代理（Qoder Agent、CLI 或其他工具）的最高行为约束。
> 与 `.qoder/rules/` 冲突时以 rules 为准；与用户当次明确指令冲突时以用户为准。

## 0. 项目定位

TestSDD 是一个按 **Harness + OpenSpec + Superpowers** 三层理念初始化的 AI Coding 项目模板。

- **Harness（外层控制）**：`.qoder/`（规则 / 技能 / 命令）+ `scripts/`（验证反馈）+ `docs/reports/`（持久化报告）。
- **OpenSpec（规范层）**：`openspec/` 中的 specs（当前事实）与 changes（在途变更），先对齐规范再写代码。
- **Superpowers（方法论层）**：`.qoder/skills/` 中的可组合技能，覆盖 头脑风暴 → 计划 → 执行 → TDD → 调试 → 评审 → 收尾 全生命周期。

## 1. 强制工作流

根据请求类型选择入口，不得跳步：

| 请求类型 | 入口 | 说明 |
|---|---|---|
| 不确定要什么 / 大方向探索 | `/explore`（openspec-explore + brainstorming） | 只读分析，不写代码 |
| 新功能 / 行为变更 / 重构 | `/propose` → `/apply` → `/review` → `/verify` → `/archive` | OpenSpec 变更全流程 |
| Bug / 线上问题 | `/debug`（systematic-debugging） | 四阶段根因排查；修复需回归测试 |
| 纯问答 / 代码阅读 | 直接回答 | 不修改文件 |
| 琐碎修改（错别字、单行配置） | 直接修改 | 需在回复中说明豁免理由 |

### 变更生命周期（OpenSpec）

```
propose        人工评审        apply             review/verify        archive
openspec/  →  （用户确认）  →  逐任务 TDD   →   双重门禁         →  同步 specs/ 并归档
changes/<id>/                  tasks.md 勾选      证据报告              changes/archive/
```

## 2. 完成门禁（Definition of Done）

任何任务宣称"完成"前必须全部满足：

1. **G1 规范先行**：有对应的 OpenSpec change（琐碎修改除外）；实现与 proposal / design / spec delta 一致。
2. **G2 测试先行**：每个实现任务先写失败测试（RED），再写最小实现（GREEN），最后重构。
3. **G3 证据说话**：运行测试 / 构建 / `scripts/verify.ps1`，并在回复中粘贴关键输出。禁止"理论上应该可以"。
4. **G4 评审通过**：`/review` 无 Critical / High 级问题；有则修完并复验。
5. **G5 归档合规**：`/archive` 前 tasks.md 全部勾选、spec deltas 已同步到 `openspec/specs/`。

## 3. 目录地图

```
TestSDD/
├── AGENTS.md                  # 本文件：总纲（Qoder 自动识别）
├── backend/                   # Spring Boot 2.7.18（Java 17 / Maven 3.6.1，端口 8080）
│   └── src/                   #   main（Application / HealthController）+ test（MockMvc）
├── frontend/                  # Vue 3 + Vite 6 + TypeScript 5（Vitest + jsdom，端口 5173，/api 代理→8080）
│   ├── src/                   #   main.ts / App.vue / api/health.ts
│   └── vite.config.ts         #   代理与 vitest 配置
├── openspec/                  # 规范层（OpenSpec 2.0 兼容）
│   ├── config.yaml            #   项目上下文与产物规则
│   ├── specs/<domain>/        #   已生效规范（唯一事实来源）
│   └── changes/               #   在途变更；archive/ 为归档区
├── .qoder/
│   ├── rules/                 # 强制规则（always_on / model_decision）
│   ├── skills/                # 技能库（Superpowers + OpenSpec 工作流）
│   └── commands/              # 斜杠命令（/explore /propose /apply ...）
├── scripts/verify.ps1         # 本地验证反馈回路
└── docs/reports/              # 会话 / 修复的持久化报告
```

## 4. 关键约定

- **语言**：与用户交流用中文；OpenSpec 产物（proposal/design/tasks/spec）用中文；代码、标识符、提交信息用英文。
- **技能自动触发**：执行任何任务前先检查 `.qoder/skills/` 是否有匹配技能；工作流是强制项，不是建议。
- **计划粒度**：每个任务 2–5 分钟可完成，包含确切文件路径与验证方式。
- **提交节奏**：每个任务完成即独立提交（`feat|fix|test|docs: ...`）；不提交未验证的代码。
- **上下文卫生**：实施前清理无关上下文；一个 change 一个会话主线，避免串扰。
- **报告**：每个 change 收尾时在 `docs/reports/` 留一份简短报告（结果 / 证据 / 后续）。

## 5. 禁止事项

- 禁止在没有 OpenSpec change 的情况下实现功能级代码（琐碎修改除外，且必须说明）。
- 禁止先写实现后补测试；禁止删除或跳过失败测试来"变绿"。
- 禁止未运行验证就宣称完成 / 修复。
- 禁止未经用户确认执行 `archive`、删除变更目录、改写已生效 specs。
- 禁止在对话或代码中泄露凭据；配置类变更只做最小改动。

## 6. 验证入口

```powershell
# 一键验证（自动探测根级与 backend/ frontend/ 子项目：Node / Maven / Gradle / .NET / Python）
powershell -ExecutionPolicy Bypass -File scripts/verify.ps1

# 若安装了 OpenSpec CLI（可选，Node >= 22.20）
openspec validate <change-id>   # 校验变更产物
openspec list                   # 查看在途变更
```
