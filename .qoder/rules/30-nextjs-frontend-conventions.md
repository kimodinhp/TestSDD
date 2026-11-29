---
description: 当编写或修改 frontend/ 代码（页面、组件、取数、测试）、新增前端依赖或评估前端方案时应用，锁定 Next.js App Router 唯一写法，为 AI 生成设定门禁。
trigger: model_decision
---

# Next.js 前端约定（frontend/）

## 技术基线（固定，不擅自升级）

- Next.js **15.5.29**（`app/` 目录 / App Router）、React **19.3.1**、TypeScript `~5.7.2`
- 测试：Vitest + jsdom；**不引入 Jest**（`scripts/verify.ps1` 依赖 `npm test -- --run` 的调用约定）
- 开发服务器端口固定 **5173**（`next dev -p 5173`），`/api/*` 由 `next.config.mjs` 的 rewrites 转发到 8080

## 强制写法

1. **只用 App Router**：页面与布局放 `app/`，文件名为 `page.tsx` / `layout.tsx` / `route.ts`。
2. **RSC 边界显式化**：使用 `useState` / `useEffect` 或浏览器 API 的组件，文件首行必须是 `'use client'`。
3. **浏览器侧取数走相对路径**：`fetch('/api/...')`，依靠 rewrites 转发；后端不配置 CORS。
4. **服务端组件内不要用相对 URL 取数**：RSC 没有浏览器 origin，需绝对 URL 或直接调用后端；v1 的健康检查保持在 Client Component 内。

## 禁止事项

- 禁止 `pages/` 目录、`getServerSideProps`、`getStaticProps`、`next/router`（Pages Router 专用 API）
- 禁止引入 `vue`、`@vitejs/plugin-vue`、`vue-tsc`、`@vue/test-utils`，禁止出现 `.vue` 文件
- 禁止新增打包/转译配置（不引入 Vite、不自定义 webpack/babel）；测试运行器配置 `vitest.config.ts` 属例外
- 禁止把 `dependencies.next` 写成 `^` / `~` / `latest`
- 禁止越界引入状态管理、UI 库、组件测试库；确有需要时先走 `/propose`

## 升级策略

Next 主版本升级、更换测试运行器、引入新依赖，都必须新开 OpenSpec change，不得在功能任务里顺手升级。
