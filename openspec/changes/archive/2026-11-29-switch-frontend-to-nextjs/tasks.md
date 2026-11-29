# Tasks: switch-frontend-to-nextjs

> 执行规则：严格按序；RED → GREEN 证据必须粘贴；每任务完成即提交（英文 conventional commit）。
> 脚本/文档/配置类任务按 rule 20 豁免单元测试，但必须以"实际运行输出"作为验证。
> 硬约束：`frontend/` 是 **git submodule**（→ `github.com/kimodinhp/frontend`），必须先子仓库 commit/push，再回主仓库更新 gitlink（AGENTS §3.1）。
> 固定基线：`next@15.5.29`、`react/react-dom@19.3.1`、TypeScript `~5.7.2`、`vitest@^3`、端口 5173（前端）/ 8080（后端）。

## 0. 基线锚点

- [x] 0.1 记录回滚锚点并确认工作树干净 — Files: 无（只读）；Verify: `git -C frontend status --short` 无输出；`git -C frontend log --oneline -1` 输出旧 Vue 骨架 commit SHA（粘贴到回复中，作为 design.md R1 的回滚锚点）
  - 实测：基线 `verify.ps1` → `RESULT: PASS`（2 组）；`git -C frontend status --short` 无输出；**回滚锚点 = `cc7054c`**（`chore(frontend): ignore build artifacts`）

## 1. 前端工程替换（Submodule: frontend）

- [x] 1.1 重写 `frontend/package.json`：scripts 为 `dev: next dev -p 5173`、`build: next build`、`start: next start -p 5173`、`test: vitest`；dependencies 固定 `next@15.5.29`、`react@19.3.1`、`react-dom@19.3.1`（**不用 `^`**）；devDependencies 保留 `typescript@~5.7.2`、`vitest@^3.2.4`、`jsdom@^25.0.1`，新增 `@types/react`、`@types/react-dom`、`@types/node`，移除 `vue`、`@vitejs/plugin-vue`、`vue-tsc`、`@vue/test-utils` — Files: `frontend/package.json`；Verify: `node -e "const p=require('./frontend/package.json');console.log(JSON.stringify(p.dependencies))"` 输出仅含 next/react/react-dom 且版本无 `^`
- [x] 1.2 新增 `frontend/next.config.mjs`（`reactStrictMode: true`、`output: 'standalone'`、rewrites `/api/:path*` → `http://localhost:8080/api/:path*`）与 `frontend/tsconfig.json`（Next 15 基线：`target ES2022`、`lib [dom,dom.iterable,esnext]`、`jsx preserve`、`moduleResolution bundler`、`strict true`、`plugins:[{name:'next'}]`、`paths {"@/*":["./src/*"]}`、`include: [next-env.d.ts, **/*.ts, **/*.tsx, .next/types/**/*.ts]`）与 `frontend/vitest.config.ts`（`environment: 'jsdom'`、`globals: true`）— Files: 上述 3 文件；Verify: `npm --prefix frontend install` 退出码 0，且 `node -e "console.log(require('./frontend/node_modules/next/package.json').version)"` 输出 `15.5.29`
- [x] 1.3 RED：`frontend/src/lib/health.test.ts`——从 `frontend/src/api/health.test.ts` 等价迁移 3 个用例（UP 返回 payload / 非 2xx 抛错 / 畸形 payload 抛错），import 改为 `./health` — Files: 测试文件；Verify: `npm --prefix frontend test -- --run` 失败，输出含 `Failed to resolve import "./health"`（Test Files 1 failed，exit 非 0）
- [x] 1.4 GREEN：`frontend/src/lib/health.ts`——从 `frontend/src/api/health.ts` 等价迁移（`HealthPayload` 接口 + `fetchHealth()`：fetch `/api/health`、非 ok 抛错、status 缺失抛错），逻辑不得改动 — Files: 实现文件；Verify: `npm --prefix frontend test -- --run` 通过（Test Files 1 passed，Tests 3 passed）
> **执行期偏离（2026-11-29）**：原 1.5 要求「页面骨架 + `next build` 通过」、1.6 才删 Vue 残留。实测 `next build` 的类型检查会扫到 `src/main.ts`（`import { createApp } from 'vue'`）并报 `Cannot find module 'vue'`——因为 Vue 依赖已在 1.2 移除。故将**构建门禁后移到 1.6**（删除后再构建）。仅调整执行顺序，不改产物与验收标准。

- [x] 1.5 页面骨架：`frontend/app/layout.tsx`（`<html lang="zh-CN">` + `metadata.title='TestSDD'` + 引入 `globals.css`）、`frontend/app/globals.css`（承接原 `App.vue` 的全局样式）、`frontend/app/page.tsx`（Server Component 外壳，标题 + `<HealthStatus />`）、`frontend/app/health-status.tsx`（首行 `'use client'`，`useEffect` 调用 `fetchHealth()`，`<strong data-testid="health-status">{status}</strong>` + detail 展示）— Files: 上述 4 文件；Verify: `Get-ChildItem frontend/app` 列出 4 个文件；`npm --prefix frontend test -- --run` 仍通过（构建门禁见 1.6）
- [x] 1.6 删除 Vue 残留并跑构建门禁：`frontend/index.html`、`frontend/vite.config.ts`、`frontend/src/main.ts`、`frontend/src/App.vue`、`frontend/src/api/health.ts`、`frontend/src/api/health.test.ts`，并清理本地产物 `frontend/dist/` — Verify: `Get-ChildItem -Path frontend/src,frontend/app -Recurse -Include *.vue` 无输出；`Get-ChildItem -Path frontend -Filter index.html -Depth 1` 无输出；`npm --prefix frontend test -- --run` 通过（Tests 3 passed）；`npm --prefix frontend run build` 成功（输出含 `Compiled successfully` 与 Route `/`），且生成 `frontend/.next/`
- [x] 1.7 子仓库提交与推送（顺序不可颠倒）：含补齐 `frontend/.gitignore`（`.next/`、`next-env.d.ts`、`*.tsbuildinfo`——子仓库自带 .gitignore 才是忽略 `.next/` 的正确位置，根级忽略行见 2.1）— Files: `frontend/**`；Verify: `git -C frontend add -A` → `git -C frontend commit -m "feat(frontend): switch to next.js app router"` → `git -C frontend push`；随后回主仓库 `git add frontend`；`git submodule status` 指针等于子仓库新 HEAD（若远端凭据/网络不可用，记录实际错误并保留本地提交，由用户在具备凭据的环境 push）

## 2. Harness、规则与文档（主仓库）

- [x] 2.1 根 `.gitignore` 新增 `frontend/.next/`（保留既有 `frontend/dist/` 忽略行；子仓库内 `.next/` 由 1.7 补的 `frontend/.gitignore` 负责）— Files: `.gitignore`；Verify: `npm --prefix frontend run build` 之后执行 `git status --untracked-files=all`，输出中不出现 `frontend/.next/`
- [x] 2.2 新增 `.qoder/rules/30-nextjs-frontend-conventions.md`（model_decision 规则）：锁定 App Router（`app/` 目录）；禁止 `pages/` 目录、`getServerSideProps`/`getStaticProps`、`next/router`、任何 Vue 依赖或 `.vue` 文件；接口一律经 rewrite 走 `/api/*` 相对路径；Next 主版本固定，升级必须新开 change — Files: 规则文件；Verify: `Select-String -Path .qoder/rules/30-nextjs-frontend-conventions.md -Pattern 'pages/','getServerSideProps','next/router','.vue'` 四条均有命中
- [x] 2.3 更新 `AGENTS.md`：§0 技术栈表 frontend 行改为 `Vue 3 + Vite` → `Next.js 15 App Router + React 19 + TS（Vitest）`；§3 目录地图 `frontend/` 说明与 `vite.config.ts` 行改为 `next.config.mjs`；§3.1 保持子模块说明不变 — Files: `AGENTS.md`；Verify: `Select-String -Path AGENTS.md -Pattern 'Vue 3','vite.config.ts'` 无命中；`Select-String -Path AGENTS.md -Pattern 'Next.js'` 有命中
- [x] 2.4 更新 `README.md` 快速开始：`npm --prefix frontend install` / `run dev`（5173）/ `run build` / `test -- --run`；代理说明由 "Vite server.proxy" 改为 "Next rewrites `/api/:path*` → 8080"；保留后端 8080 与 `scripts/verify.ps1` 说明 — Files: `README.md`；Verify: 文档中每条命令与 1.6 / 3.1 的实测输出逐条对应（差异处立即修正文档而非代码）
- [x] 2.5 提交（主仓库）— Commit: `chore(harness): align rules, docs and gitignore with next.js frontend`（实际拆为两个提交：`4c130ce feat(frontend): bump submodule to next.js app router` + `1684b36 chore(harness): ...`，将 gitlink 与 harness 改动分开）；Verify: `git log --oneline -1` 显示该提交

## 3. 联调与验收

- [x] 3.1 联调冒烟：启动后端 `mvn -f backend/pom.xml spring-boot:run`（8080）与前端 `npm --prefix frontend run dev`（5173）— Verify: `curl.exe -s -o NUL -w "%{http_code}" http://localhost:5173/api/health` 输出 `200`；`curl.exe -s http://localhost:5173/api/health` 含 `"status":"UP"`；`curl.exe -s http://localhost:5173/` 的 HTML 含 `TestSDD`；结束后两个端口均释放（`Get-NetTCPConnection -LocalPort 5173,8080` 无监听）
- [x] 3.2 一键验证（G3 门禁）：`powershell -ExecutionPolicy Bypass -File scripts/verify.ps1` — Verify: 输出 `PASSED: mvn test (backend)` + `PASSED: npm test (frontend)` + `RESULT: PASS`，exit 0
- [x] 3.3 变更报告：`docs/reports/2026-11-29-switch-frontend-to-nextjs.md`，含「结果 / 证据（1.3 RED、1.4 GREEN、1.5 build、3.1 冒烟、3.2 verify）/ 后续（Dockerfile 与 Vercel 部署配置、Todo 模块实施）」三段 — Files: 报告文件；Verify: 文件存在且三个一级小节齐全；`git status --short` 在两仓库均干净

## 4. /review 修复（评审后追加，2026-11-29）

> 独立评审（CodeReview 子代理）结论：0 Critical / 0 High。下列为 Medium/Low 的处理。

- [x] 4.1 M1（Medium）`vitest.config.ts` 的 include 只扫 `src/`，`app/` 下的测试会被静默跳过（假绿）— 实证：放入 `app/__include-probe.test.ts` 后命令仍只跑 `1 file / 3 tests` 且退出 0；修复后同命令收集到 `2 files / 4 tests`，删除探针后回到 `1 file / 3 tests` — Files: `frontend/vitest.config.ts`；Verify: `npm --prefix frontend test -- --run`
- [x] 4.2 M1 附带：补 `@` → `./src` 别名（否则 `app/` 测试 import `@/lib/health` 会解析失败），并删掉无消费者的 `globals: true`（全部测试显式 `import` 自 vitest）— Files: 同上
- [x] 4.3 L2（Low）规则自相矛盾：`禁止在 next.config.mjs 之外新增构建配置` 与 `vitest.config.ts` 冲突，改为“禁止新增打包/转译配置（不引入 Vite、不自定义 webpack/babel）；测试运行器配置 `vitest.config.ts` 属例外” — Files: `.qoder/rules/30-nextjs-frontend-conventions.md`
- [x] 4.4 L1（Low）`next start` + `output: 'standalone'` 的告警属预期行为，已在 `next.config.mjs` 注释说明；改用 `node .next/standalone/server.js` 留给 `add-container-deploy`
- [x] 4.5 L3（Low）`next dev`（3.1 冒烟）会覆盖 build 产物，导致 `.next/standalone` 不可复核 → 评审后重跑 `npm --prefix frontend run build`，`Test-Path frontend/.next/standalone` = True
