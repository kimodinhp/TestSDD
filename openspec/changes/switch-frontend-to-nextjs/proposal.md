# Change: 前端框架由 Vue 3 + Vite 切换为 Next.js App Router

## Why

当前 `frontend/` 是 Vue 3 + Vite 骨架（[platform spec](../../specs/platform/spec.md) 第 8–9 行），但实际团队约束是：**3 人全员熟悉 React、8 周必须上线 MVP、AI 辅助开发为主、部署限于 Vercel 或 Docker**。让团队在 8 周内同时学习 Vue 3 + Nuxt 吃掉了关键路径，且 Vue/Nuxt 在训练数据中的版本混杂会让 AI 产出"语法正确但版本错误"的代码，而团队没有 Vue 语感、无法自查。

现在切换的成本是历史最低点：前端仅 4 个源文件（`App.vue` / `main.ts` / `api/health.ts` / `api/health.test.ts`）+ 1 个 `vite.config.ts`，全是骨架代码，无业务逻辑。**晚一个迭代再换，成本会翻数倍。**

选型依据（五维打分、权重、决策规则、被否决方案）完整记录在 [design.md](./design.md)，本提案不重复论证，只划范围。

## What Changes

- **替换** `frontend/` 技术栈：Vue 3 + Vite → **Next.js 15 App Router（React 19）+ TypeScript**
  - 端口保持 **5173**（`next dev -p 5173` / `next start -p 5173`），不改文档里的既有端口约定
  - `/api/*` 转发方式由 Vite `server.proxy` 改为 Next `rewrites()`，语义不变：前端 5173 → 后端 8080，后端仍零 CORS 配置
  - 目录由 `src/main.ts + src/App.vue` 改为 `app/layout.tsx + app/page.tsx + app/health-status.tsx`（RSC 外壳 + Client Component 取数）
- **迁移**健康检查取数逻辑：`src/api/health.ts` → `src/lib/health.ts`，逻辑与 3 个测试用例保持等价（UP 返回 / 非 2xx 抛错 / 畸形 payload 抛错）
- **保留** Vitest 作为测试运行器（不换 Jest）：`verify.ps1` 依赖 `npm --prefix frontend test -- --run` 这一调用约定，换运行器会波及 Harness
- **删除** Vue 相关文件与依赖：`index.html`、`vite.config.ts`、`src/main.ts`、`src/App.vue`、`src/api/**`、`vue`/`@vitejs/plugin-vue`/`vue-tsc`/`@vue/test-utils`
- **新增** `.qoder/rules/30-nextjs-frontend-conventions.md`：锁死 App Router 写法、禁止 `pages/` 与 Pages Router API，把"AI 生成一致性"从口头约定变成门禁
- **修改** 根 `.gitignore`：新增 `frontend/.next/`
- **同步** `AGENTS.md`（技术栈表与目录地图）、`README.md`（启动/构建/测试命令、代理说明）
- **不动** `backend/`：Spring Boot 2.7.18 + `javax.*` + Maven 3.6.1 + MockMvc 测试全部原样保留

## Impact

- Affected specs: `specs/platform`（1 条 MODIFIED + 2 条 ADDED，见 `specs/platform/spec.md`）
- Affected code:
  - `frontend/**`（**git submodule**，整体替换：新增 `next.config.mjs` / `tsconfig.json` / `app/**` / `src/lib/**` / `vitest.config.ts`，删除 Vue 文件）
  - `.gitignore`、`AGENTS.md`、`README.md`（主仓库）
  - `.qoder/rules/30-nextjs-frontend-conventions.md`（新增，主仓库）
  - `docs/reports/2026-11-29-switch-frontend-to-nextjs.md`（收尾报告）
- Breaking changes: **有**
  1. 前端框架整体替换，旧 Vue 入口（`index.html` + `src/main.ts`）作废，任何依赖 Vue 组件的后续工作需改用 React
  2. 首次拉取后必须重跑 `npm --prefix frontend install`（依赖集合完全变化）
  3. `frontend` 子仓库需先提交并推送，主仓库再更新 gitlink，否则出现指针悬空
  - 后端 API 契约（`GET /api/health`）与端口（8080 / 5173）**不变**，因此不存在后端联动改动

## Non-goals

- 不实现任何 Todo 业务功能（CRUD/校验/分页均不属本次范围）
- 不改后端：不升级 Spring Boot、不做 `javax → jakarta` 迁移、不改 Maven
- 不引入 App Router 进阶能力：Route Handlers、Server Actions、Middleware、ISR/SSG 数据获取、`next/image` 优化、i18n
- 本次页面仍是客户端 `useEffect` 取健康状态，不做 SSR 数据获取
- 不引入状态管理（Redux/Zustand）、UI 库（shadcn/MUI）、组件测试库（`@testing-library/react`）——测试范围与旧骨架对齐，仅覆盖 fetch 层
- 不写 Dockerfile、不在 Vercel 建项目：仅在 `next.config.mjs` 打开 `output: 'standalone'` 为 Docker 留口，实际部署配置另开 change
- 不做 ESLint/Prettier 规则集，不引入 CI
- 不实施 Nuxt 方案（作为 design.md 的被否决备选保留）
