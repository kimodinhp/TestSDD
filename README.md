# AIWorkSpace

按 **Harness + OpenSpec + Superpowers** 理念构建的 AI 工作空间（Qoder IDE 优先）；GitHub 仓库名仍为 `TestSDD`。

工作空间由三个仓库组成：根仓库（Harness + OpenSpec 规范）通过 git submodule 管理 `frontend/`（[kimodinhp/frontend](https://github.com/kimodinhp/frontend)）与 `backend/`（[kimodinhp/backend](https://github.com/kimodinhp/backend)）。

- **Harness**：让代理可被约束、可被验证、可留下可追溯记录（`.qoder/` + `scripts/` + `docs/reports/`）。
- **OpenSpec**：规范驱动开发——任何变更先写提案与规格增量，再写代码（参考 [Fission-AI/OpenSpec](https://github.com/Fission-AI/OpenSpec)）。
- **Superpowers**：可组合技能方法论——头脑风暴 → 计划 → 执行 → TDD → 调试 → 评审 → 收尾（参考 [obra/superpowers](https://github.com/obra/superpowers)）。

## 快速开始

1. 克隆（含子模块）：`git clone --recurse-submodules https://github.com/kimodinhp/TestSDD.git`（已有克隆：`git submodule update --init --recursive`）。
2. 用 Qoder IDE 打开本项目，进入 **Agent 模式**。
3. 按场景选择入口：

| 场景 | 命令 | 产出 |
|---|---|---|
| 想法还不清晰 | `/explore 想做暗色模式` | 方案对比 + 推荐（不写代码） |
| 明确的新需求 | `/propose add-dark-mode` | `openspec/changes/add-dark-mode/`（提案、设计、任务、规格增量） |
| 实施已批准的变更 | `/apply add-dark-mode` | 按 tasks.md 逐项 TDD 实施 |
| 代码评审 | `/review` | 问题按严重级别分类，Critical/High 阻断 |
| 验收变更 | `/verify add-dark-mode` | 实现与计划一致性报告 |
| 归档 | `/archive add-dark-mode` | 规格同步进 `openspec/specs/`，变更移入 archive |
| 排查 Bug | `/debug 登录偶发 401` | 四阶段根因分析 + 回归测试 |

4. 每个任务完成后运行验证：`powershell -ExecutionPolicy Bypass -File scripts/verify.ps1`（自动探测根级与 `backend/`、`frontend/` 子项目工具链）

## 运行骨架应用

技术栈：Spring Boot 2.7.18（Java 17，Maven 3.6.1）+ Next.js 15 App Router + React 19 + TypeScript 5。

启动顺序（开发期前后端分离，各开一个终端）：

```powershell
# 1) 后端（端口 8080）
mvn -f backend/pom.xml spring-boot:run

# 2) 前端（端口 5173，/api 经 Next rewrites 转发到 http://localhost:8080）
npm --prefix frontend install        # 首次
npm --prefix frontend run dev
```

验证：

```powershell
curl.exe http://localhost:8080/api/health   # 直连后端 → {"status":"UP",...}
curl.exe http://localhost:5173/api/health   # 经 Next rewrites 代理 → 同上
mvn -f backend/pom.xml test                 # 后端测试
npm --prefix frontend test -- --run         # 前端测试
npm --prefix frontend run build             # 前端生产构建（生成 frontend/.next/）
```

> 本机注意：若 `npm` 命令命中被执行策略拦截（npm.ps1），请改用 `npm.cmd`；npm 缓存已由根目录与 `frontend/.npmrc` 指向项目内 `.npm-cache` 目录（规避全局缓存目录不可写，见 change design R6）。

> 子模块说明：`frontend/`、`backend/` 是独立仓库（submodule）。代码改动请在子仓库内提交并推送，再在主仓库提交 gitlink 指针；细节见 `AGENTS.md` §3.1。

## 目录结构

```
AIWorkSpace/（GitHub 仓库名：TestSDD）
├── AGENTS.md                    # Harness 总纲（行为约束 / 门禁 / 路由）
├── .gitmodules                  # 子模块定义（frontend / backend → GitHub）
├── backend/                     # [git submodule] Spring Boot 2.7.18（Java 17 / Maven 3.6.1）
│   └── src/                     #   main（Application / HealthController）+ test
├── frontend/                    # [git submodule] Next.js 15 App Router + React 19（Vitest）
│   ├── app/                     #   layout.tsx / page.tsx / health-status.tsx
│   └── src/lib/                 #   health.ts + health.test.ts
├── openspec/
│   ├── config.yaml              # 项目上下文与产物规则
│   ├── specs/                   # 已生效规范（事实来源）
│   └── changes/                 # 在途变更 + archive/ 归档区
├── .qoder/
│   ├── rules/                   # 自动规则（always_on / model_decision）
│   ├── skills/                  # 14 个技能（方法论 + 工作流）
│   └── commands/                # 斜杠命令
├── scripts/verify.ps1           # 一键验证（自动探测工具链）
└── docs/reports/                # 持久化报告模板与产出
```

## 可选：安装 OpenSpec CLI

模板不依赖 CLI（技能中已内置同等流程）。如需 CLI 校验/归档能力（需 Node >= 22.20）：

```powershell
npm install -g @fission-ai/openspec@latest
openspec validate <change-id>
```

> 手工初始化的结构与 OpenSpec 2.0 兼容；若日后运行 `openspec init`，它会补装 `.agents/skills/` 等工具桥接文件，不会破坏现有目录。

## 扩展方式

- **新增技能**：在 `.qoder/skills/<name>/SKILL.md` 创建（frontmatter 含 `name`、`description`）。
- **新增命令**：在 `.qoder/commands/<name>.md` 创建（frontmatter 含 `description`）。
- **调整规范策略**：编辑 `openspec/config.yaml` 的 `context` / `rules` / `operations`。
- **修改门禁**：编辑 `.qoder/rules/`，规则优先级高于 AGENTS.md。
