# switch-frontend-to-nextjs

- 日期: 2026-11-29
- 类型: change
- 关联: openspec/changes/archive/2026-11-29-switch-frontend-to-nextjs/（已归档）

## 结果（Outcome）

前端由 **Vue 3 + Vite** 切换为 **Next.js 15.5.29 App Router（React 19.3.1）+ TypeScript**，后端 **Spring Boot 2.7.18 零改动**。

- 端口与代理语义不变：前端 5173（`next dev -p 5173`），`/api/*` 由 `next.config.mjs` 的 `rewrites()` 转发到 `localhost:8080`，后端仍无 CORS 配置
- 取数逻辑等价迁移：`src/api/health.ts` → `src/lib/health.ts`（git 识别为 100% rename），3 个用例语义不变
- 页面结构转为 RSC 边界显式化：`app/page.tsx`（Server Component 外壳）+ `app/health-status.tsx`（`'use client'` + `useEffect`）
- Vue 遗留全部清除（`index.html` / `vite.config.ts` / `src/main.ts` / `src/App.vue` / `src/api/**` / 4 个 Vue 依赖）
- `next.config.mjs` 打开 `output: 'standalone'`，为 Docker 部署留口
- 新增 `.qoder/rules/30-nextjs-frontend-conventions.md`，把「禁 `pages/`、禁 Pages Router API、禁 Vue」变成门禁
- `AGENTS.md` / `README.md` / 根与子仓库 `.gitignore` 已同步

选型结论（详见 change 的 `design.md`）：**Next.js 8.50 + Spring Boot 7.08 = 15.58**，高于 Next.js 全栈 15.20、Nuxt 组合 13.56 / 13.18。

## 证据（Evidence）

- 基线: `scripts/verify.ps1` → `RESULT: PASS`（2 组）；子仓库回滚锚点 `cc7054c`，工作树干净
- RED（1.3）: `npm --prefix frontend test -- --run` → `Failed to resolve import "./health"`，`Test Files 1 failed | 1 passed`，exit 1
- GREEN（1.4）: 同命令 → `Test Files 2 passed (2) / Tests 6 passed (6)`（旧 Vue 测试共存期）；删除遗留后 → `1 passed / 3 passed`
- 构建（1.6）: `npm --prefix frontend run build` → `Compiled successfully`，Route `/` 598 B / First Load JS 103 kB，且 `frontend/.next/standalone` 存在
- 类型门禁（反向证据）: 删除 Vue 文件前 `next build` 报 `./src/main.ts Cannot find module 'vue'` —— 证明类型检查确实覆盖全项目，非假绿
- 冒烟（3.1）: 8080 + 5173 同时运行 → `GET http://localhost:5173/api/health` = `200`，body `{"version":"0.1.0","app":"test-sdd-backend","status":"UP"}`；`GET /` 含 `TestSDD`；结束后 5173/8080 均返回 `000`（端口已释放，无残留进程）
- 一键验证（3.2）: `scripts/verify.ps1` → `PASSED: mvn test (backend)` + `PASSED: npm test (frontend)` + `RESULT: PASS`，exit 0
- 提交: `frontend` 子仓库 `80522d7`（切换）+ `59ddb93`（评审修复，已推送）；主仓库 `4c130ce`（gitlink）+ `1684b36`（harness）
- 评审后复验: `npm --prefix frontend test -- --run` → `1 file / 3 tests` 通过；`npm --prefix frontend run build` → `Compiled successfully`，`Test-Path frontend/.next/standalone` = `True`（重新生成，此前被 3.1 的 `next dev` 覆盖）

## 关键决策（Decisions）

- **前端选 Next.js 而非 Nuxt**：30% 权重的 AI 生成质量上，Next 的风险是"Pages Router 混写"（可治理，规则层锁死即消除）；Nuxt 的风险是 Vue 2/3 + Nuxt 2/3 四套写法互相污染（不可治理，团队无 Vue 语感无法自查）
- **后端保持 Spring Boot**：与 Next.js 全栈只差 0.38 分（噪声区间），但后端约定强度 7.5 vs 3.5，且既有 spec / MockMvc / verify.ps1 零返工；自建 MySQL 8 无法跑 Vercel serverless，Next 全栈的部署卖点失效
- **端口沿用 5173**：框架替换已经够大，端口再变会让 README、platform spec、冒烟脚本三处同时漂移
- **保留 Vitest，不换 Jest**：`verify.ps1` 依赖 `npm test -- --run` 约定；换运行器属另一件事
- **`next` 固定 15.5.29、不用 `^`**：压住 App Router API 漂移，并写入 spec 成为可校验要求
- **RSC 边界显式化**：给后续 AI 生成定模板；在 Server Component 里用相对 URL 取数会构建期报错，边界被破坏即暴露

## 评审（/review，2026-11-29）

独立 CodeReview 子代理评审 `frontend cc7054c..80522d7` + 主仓库 `97214c9..9cd326d`，结论 **0 Critical / 0 High**。

- **M1（Medium，已修）** `vitest.config.ts` 的 `include` 只扫 `src/**`，而旧 `vite.config.ts` 未声明 include（默认覆盖全仓）→ 放在 `app/` 下的组件测试会被**静默跳过**，命令仍是绿、退出 0。
  - 实证（RED）：放入 `app/__include-probe.test.ts` 后 `npm test -- --run` 仍只跑 `1 file / 3 tests`；
  - 修复后（GREEN）：同一命令 `2 files / 4 tests`；删除探针后 `1 file / 3 tests`；
  - 附带补 `@` → `./src` 别名（否则 app 侧测试 `import '@/lib/health'` 解析失败），并删掉无消费者的 `globals: true`。
- **L1（Low，已注释说明）** `output: 'standalone'` 下 `next start` 会告警 `does not work with "output: standalone"`（功能不阻断）。已在 `next.config.mjs` 注明属预期行为，生产容器应 `node .next/standalone/server.js`；`start` 脚本改造归入 `add-container-deploy`。
- **L2（Low，已修）** 门禁规则自相矛盾：原写“禁止在 `next.config.mjs` 之外新增构建配置”，却与必需的 `vitest.config.ts` 冲突 → 改为“禁止新增打包/转译配置（不引入 Vite、不自定义 webpack/babel）；测试运行器配置 `vitest.config.ts` 属例外”。
- **L3（Low，已复核）** 3.1 的 `next dev` 覆盖了 1.6 的 build 产物（`.next` 无 `BUILD_ID`/`standalone`），导致“可容器化” Scenario 的本地证据不可复核 → 已重跑 `run build` 并断言 `.next/standalone` 存在。根因（`verify.ps1` 不跑 build）仍由 `improve-frontend-verify-gate` 根治。
- 规格符合性核对全部 PASS：无 Vue/Pages Router 残留、`next` 精确 `15.5.29`、`npm test -- --run` 契约可用、rewrites 仅匹配 `/api/:path*` 不误伤 `/_next/*`、`'use client'` 边界与 `cancelled` 清理正确、无凭据泄露、lock 文件无意外依赖、gitlink 可复现。

## 偏差与后续（Deviations & Follow-ups）

- 偏差（均已先更新 `tasks.md` 再继续）：
  1. **1.5/1.6 顺序调整**：`next build` 的类型检查会扫到尚未删除的 `src/main.ts`（`import { createApp } from 'vue'`），而 Vue 依赖已在 1.2 移除 → 将构建门禁后移到删除之后（记录于 tasks.md「执行期偏离」）
  2. **`frontend/.gitignore` 增补**：`.next/`、`next-env.d.ts`、`*.tsbuildinfo` —— 子仓库自带 .gitignore 才是忽略 `.next/` 的正确位置，根级忽略行只作兜底
  3. **新增 `app/globals.css`**：承接原 `App.vue` 的全局样式，原计划只列了 3 个 app 文件
  4. **主仓库拆为两个提交**：`4c130ce`（gitlink）与 `1684b36`（harness），避免"指针变更"淹没文档改动
- 遗留：`frontend/dist/` 空目录仍在（文件已删，目录被 .gitignore 忽略，git 不跟踪）
- 后续（各自新开 change）：
  - `add-container-deploy`：多阶段 Dockerfile 使用 `.next/standalone`，以及 Vercel 项目配置（二选一或并行）；并处理 `npm start` 与 standalone 的告警（改用 `node .next/standalone/server.js`）
  - `improve-frontend-verify-gate`（沿用上次评审建议）：`verify.ps1` 前端分支追加 `run build`，消除"测试绿但构建红"的假绿窗口
  - Todo 模块实施（按已生效的 Todo 规格）

## 验收（/verify，2026-11-29）

**Verdict: PASS**

- Tasks：21/21 已勾选，0 未勾选（含 `/review` 修复的 4.x 四项）
- Scenarios：8/8 有可执行证据（下表）

| Scenario | 证据（本次实跑） |
|---|---|
| 无 Vue 残留 | `git -C frontend ls-files '*.vue'` 空；`package.json` 无 `vue` 依赖 |
| 无 Pages Router 残留 | `Test-Path frontend/pages` = False；`git grep -E "getServerSideProps\|getStaticProps\|next/router"` 空 |
| Next 主版本固定 | `dependencies.next` = `15.5.29`（无范围符号） |
| 一次性执行 | `npm --prefix frontend test -- --run` → `1 file / 3 tests`，退出 0 |
| 失败传播退出码 | 临时失败用例 → `Tests 1 failed` + `EXITCODE:1`（探针已删） |
| 后端健康检查 | `HealthControllerTest#healthEndpointReturnsUp`（MockMvc 断言 `status().isOk()` + `$.status = UP`）在 JDK 17.0.15 下通过 |
| 前端通过代理访问后端 | 8080 + 5173 同时运行：`GET localhost:5173/api/health` = `200`，body `{"status":"UP",...}`；`GET /` 含 `TestSDD`；结束后 5173/8080 均 `000` |
| 生产构建可容器化 | `run build` → `Compiled successfully`；`Test-Path frontend/.next/standalone` = True；`BUILD_ID` = True |

- `scripts/verify.ps1`：`PASSED: mvn test (backend)` + `PASSED: npm test (frontend)` + `RESULT: PASS`，exit 0
- 偏差记录：已在 `tasks.md`（执行期偏离）与本报告「偏差与后续」中记录，无口头欠账
- 仓库状态：两仓库 `git status --short` 均空，主仓库已推送至 `9054592`

## 归档（/archive，2026-11-29）

- 规格同步：`openspec/changes/.../specs/platform/spec.md` 的 2 条 ADDED（前端框架唯一性、前端测试脚本契约）已追加，1 条 MODIFIED（前后端分离的开发期布局，含新增 Scenario「生产构建可容器化」）已替换入 `openspec/specs/platform/spec.md`；REMOVED 为空，无删除
- 目录迁移：`openspec/changes/switch-frontend-to-nextjs/` → `openspec/changes/archive/2026-11-29-switch-frontend-to-nextjs/`
- 在途变更：清零（`openspec/changes/` 下仅剩 `archive/` 与 `README.md`）
