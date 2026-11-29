# Design: 前端框架由 Vue 3 + Vite 切换为 Next.js App Router

> 本文同时是本次**前后端技术选型决策记录（ADR）**。结论先行，评分在后，落地实现与风险清单在文末。
> 输入约束（用户提供）：3 人团队全员熟悉 React；8 周必须上线 MVP；部署限于 Vercel 或 Docker；AI 辅助开发为主，追求最高 AI 生成质量。

## 0. 结论

| 组合 | 前端 | 后端 | 总分 |
|---|---|---|---|
| **采纳** | **Next.js 15 (App Router)** 8.50 | **Spring Boot 2.7.18（现状不动）** 7.08 | **15.58** |
| 备选 | Next.js 8.50 | Next.js Route Handlers 6.70 | 15.20 |
| 否决 | Nuxt 6.48 | Spring Boot 7.08 | 13.56 |
| 否决 | Nuxt 6.48 | Next.js 6.70 | 13.18 |

**采纳 Next.js（前端）+ Spring Boot（后端不变）。** 但必须诚实标注：前两名只差 0.38 分，在统计上属噪声，所以真正的决策点不是分数，而是团队对"多学一门 Java"的风险偏好——见 §3 决策规则。

后端维持 Spring Boot 的决定性理由不止于分数：`openspec/specs/platform` 已生效该事实，MockMvc 测试、`verify.ps1`、`AGENTS.md` 全部围绕它建立，改动它属于另一个 change；而"后端换 Next.js"会把项目从"前后端分离"降级为"单语言但无架构约定"，收益不足以支付这个代价。

## 1. 维度权重与理由

权重不是通用模板，而是直接对齐上面四条约束：

| 维度 | 权重 | 理由 |
|---|---|---|
| AI 生成质量 | 30% | 用户明确"AI 辅助开发为主"，这是第一优先级 |
| 团队学习成本 | 25% | 3 人 / 8 周 / 必须上线，学习成本直接吃关键路径 |
| 框架约定强度 | 15% | 约定越强 → AI 可选写法越少 → 输出越一致，是 AI 质量的放大器 |
| 生态成熟度 | 15% | 决定 AI 卡住时是否有参考答案可检索 |
| 部署敏捷度 | 15% | 已锁定 Vercel / Docker 两个选项 |

评分采用 10 分制，加权总分 = Σ(得分 × 权重)。

## 2. 五维详细打分

### 2.1 前端：Next.js vs Nuxt

| 维度 | 权重 | Next.js | Nuxt | 关键论据 |
|---|---|---|---|---|
| AI 生成质量 | 30% | **8.5** | 6.5 | React 采样密度约为 Vue 的 3–5 倍；Next 有海量官方示例与 shadcn/TanStack 组合范式，AI 可直接命中成熟配方 |
| 框架约定强度 | 15% | 7.5 | **8.0** | Nuxt 的目录约定 + 自动导入更收敛；Next 同一件事存在 Route Handler / Server Action / RSC 三种写法，需靠规则收口 |
| 生态成熟度 | 15% | **9.0** | 7.5 | Auth.js、shadcn/ui、Drizzle/Prisma 集成均为一等公民；Vercel 平台即为 Next 而生 |
| 部署敏捷度 | 15% | **9.0** | 8.0 | Vercel 零配置（ISR / 图片优化 / Edge）；Nuxt 走 Nitro preset 亦可用，但非首选路径 |
| 团队学习成本 | 25% | **8.5** | 4.0 | 全员会 React → 只学 App Router 边界；Nuxt 要同时学 Vue 3 + Nuxt 约定，8 周内必踩坑 |
| **加权总分** | | **8.50** | **6.48** | |

计算过程：

- Next.js = 8.5×0.30 + 7.5×0.15 + 9.0×0.15 + 9.0×0.15 + 8.5×0.25 = 2.55 + 1.125 + 1.35 + 1.35 + 2.125 = **8.50**
- Nuxt = 6.5×0.30 + 8.0×0.15 + 7.5×0.15 + 8.0×0.15 + 4.0×0.25 = 1.95 + 1.20 + 1.125 + 1.20 + 1.00 = **6.48**

**AI 质量一栏的细分判断**（这是 30% 权重的真实依据）：

1. **数据密度**：React/Next 的可用样本量显著高于 Vue/Nuxt，同等 prompt 下首个可用片段的概率更高。
2. **版本歧义风险（决定性）**：Next 的风险是"Pages Router 与 App Router 混写"（`getServerSideProps` 混进 `app/`），这是**可治理**的——规则层锁死一种写法即可。Nuxt 的风险是 Vue 2 Options API / Vue 3 Composition API / Nuxt 2 / Nuxt 3 四套写法互相污染，产出"语法正确但版本错误"，且**团队无 Vue 语感、无法自查**，属**不可治理**风险。对全员 React 的团队，这一点直接决定成败。
3. **可验证性**：两者都是 TS 强类型 + 构建期报错，反馈回路等长；差异在"约定是否唯一"，已计入"框架约定强度"维度，不重复计分。

### 2.2 后端：Spring Boot vs Next.js Route Handlers

| 维度 | 权重 | Spring Boot | Next.js | 关键论据 |
|---|---|---|---|---|
| AI 生成质量 | 30% | **8.5** | 6.0 | Controller/Service/Repository 三件套是训练数据中最稳定的范式之一；编译期强类型 + Maven 失败即反馈，自纠错回路最短 |
| 框架约定强度 | 15% | **7.5** | 3.5 | Spring 对分层/事务/校验/异常处理有默认答案；Next 的"后端"没有任何架构约定，AI 每次都要重新发明分层 |
| 生态成熟度 | 15% | **9.5** | 6.5 | 事务边界、Bean Validation、Flyway、MockMvc 全部内置；Node 侧靠拼装，auth/后台任务/连接池各选一套 |
| 部署敏捷度 | 15% | 6.5 | **8.5** | Spring 只能走 Docker（Vercel 不支持 JVM），镜像 200MB+；Next 可直上 Vercel |
| 团队学习成本 | 25% | 4.0 | **8.5** | 3 名 React 开发从零学 Java + JPA + Maven，保守按 1 周 ramp-up 计入关键路径 |
| **加权总分** | | **7.08** | **6.70** | |

计算过程：

- Spring Boot = 8.5×0.30 + 7.5×0.15 + 9.5×0.15 + 6.5×0.15 + 4.0×0.25 = 2.55 + 1.125 + 1.425 + 0.975 + 1.00 = **7.08**
- Next.js = 6.0×0.30 + 3.5×0.15 + 6.5×0.15 + 8.5×0.15 + 8.5×0.25 = 1.80 + 0.525 + 0.975 + 1.275 + 2.125 = **6.70**

**两个反直觉但必须记录的判断**：

1. **Boot 2.7.18 这个"老版本"在 AI 质量上是加分项**：2.7 使用 `javax.*`，而 3.x 使用 `jakarta.*`；模型对 2014–2022 这段最统一、最密集的写法掌握最好，生成一致性反而高。
2. **但它同时是最大陷阱**：Boot 2.7 OSS 已于 2023-11 停止维护（无免费安全补丁），且模型有相当概率生成 `jakarta.*` import 导致编译失败。既有 spec 已固定 2.7.18（受本机 Maven 3.6.1 约束，升级需先解决 Maven），因此对策只能是**规则层写死 `javax.*`**，而不是顺手升级。这条风险已记录在既有 change 的 design.md，本次不重复处理。
3. **Next.js 后端的真实短板不是性能，而是"没有答案"**：MVP 的 CRUD 能跑，但本项目 Todo 规格要求 PATCH 语义、404 不隐式创建、tags 数组校验、ISO-8601 时间——这些在 Spring 里是 `@Valid` + `@PatchMapping` 的标准动作，在 Route Handlers 里每次要手写，AI 会给出 5 种不同分层风格，长期维护成本高。

### 2.3 组合总分

- Next.js + Spring Boot = 8.50 + 7.08 = **15.58**（采纳）
- Next.js 全栈 = 8.50 + 6.70 = 15.20
- Nuxt + Spring Boot = 6.48 + 7.08 = 13.56
- Nuxt 全栈 = 6.48 + 6.70 = 13.18

### 2.4 为什么否决 Nuxt（尽管它能零改动保留 Vue）

Nuxt 技术上没有缺陷，且现状就是 Vue 3 + Vite 且已通过验证。否决理由是**约束不匹配**，不是技术优劣：

- 8 周 MVP 里，"全员学 Vue"的成本无法用"省一份 spec 改动"补偿；
- Nuxt 的优势场景是 SSR/SEO 驱动的内容站，而本项目 Todo 是登录后应用，SSR 收益接近零；
- 保留 Vue 的唯一理由是沉没成本——而这里的沉没成本是 4 个骨架文件，不值得。

## 3. 决策规则

```
默认：Next.js（前端）+ Spring Boot（后端）
  ├─ 采用条件：团队能接受 1 周 Java ramp-up，或已有 1 人写过 Java
  └─ 加分项：后端现有 spec / MockMvc 测试 / verify.ps1 全部保留，零返工

改选：Next.js 全栈（Route Handlers + Prisma/Drizzle + zod）
  ├─ 触发条件：3 人里无人写过 Java，且判定 ramp-up > 1 周
  ├─ 代价：后端无约定 → 必须自建分层与校验规则并锁进 .qoder/rules
  └─ 硬约束：MySQL 8 不能跑在 Vercel serverless（连接池/冷启动）→ 必须换托管 MySQL 或 Docker 部署，
             此时 Vercel 的收益打折
```

注意最后一条：**"Vercel 部署"与"自建 MySQL 8"互斥**。项目已有开发库 `test_sdd` 与测试库 `test_sdd_test`，说明部署大概率走 Docker——这实际上已经抵消了 Next.js 全栈的最大卖点。

## 4. 落地实现（本次 change 的范围）

### 4.1 目录与文件映射

```
frontend/
├── app/
│   ├── layout.tsx          # 根布局（<html lang="zh-CN">，metadata.title = TestSDD）
│   ├── page.tsx            # Server Component 外壳，渲染 <HealthStatus />
│   └── health-status.tsx   # 'use client'：useEffect + fetchHealth()，展示 status/detail
├── src/lib/health.ts       # 迁移自 src/api/health.ts，逻辑与校验不变
├── src/lib/health.test.ts  # 迁移自 src/api/health.test.ts，3 个用例等价
├── next.config.mjs         # rewrites + output: 'standalone'
├── vitest.config.ts        # environment: jsdom, globals: true
├── tsconfig.json           # Next 15 基线（jsx: preserve, moduleResolution: bundler, paths @/*）
├── package.json            # dev/build/start/test 四脚本
└── (删除) index.html / vite.config.ts / src/main.ts / src/App.vue / src/api/**
```

关键配置（rewrites 与 standalone，是本次唯一涉及部署形态的代码）：

```js
// next.config.mjs
export default {
  reactStrictMode: true,
  output: 'standalone',            // 为 Docker 留口；Vercel 会忽略该字段
  async rewrites() {
    return [{ source: '/api/:path*', destination: 'http://localhost:8080/api/:path*' }]
  },
}
```

### 4.2 关键决策

1. **端口沿用 5173，不用 Next 默认 3000**：`next dev -p 5173`。框架替换已经够大，端口再变会让 README、`platform spec`、冒烟脚本三处同时漂移；保持端口可把"改动面"收敛到一个变量。
2. **`/api` 用 `rewrites()` 而不是 CORS**：与既有约定一致（Vite proxy 的等价替换），后端仍是零跨域配置，生产期再按部署形态处理。
3. **RSC 边界显式化**：`app/page.tsx` 保持 Server Component，取数逻辑下沉到 `health-status.tsx` 并声明 `'use client'`。这既是 App Router 的唯一正确写法，也是给后续 AI 生成定一个模板——边界一旦被随手打破（在 Server Component 里直接 `fetch('/api/health')` 相对路径），构建期就会报错。
4. **保留 Vitest，不换 Jest**：`scripts/verify.ps1` 依赖 `npm --prefix frontend test -- --run` 的调用约定（`--run` 是 Vitest 语义）。换 Jest 需要同时改 Harness，属另一件事。同时保留既有 `vitest@^3` + `jsdom@^25` 版本，不顺手升级（避免 `vitest`/`vite` 主版本不匹配的既有坑）。
5. **`next.config.mjs` 而非 `.ts`**：TS 配置需 Next 15+ 支持，用 `.mjs` 可消除"配置能否被解析"这一层不确定性。
6. **测试范围与旧骨架对齐**：只覆盖 `src/lib/health.ts` 的 3 个用例，不引入 `@testing-library/react`。框架替换不该顺带扩大测试面。
7. **AI 约定下沉为规则文件**：新增 `.qoder/rules/30-nextjs-frontend-conventions.md`，锁 App Router、禁 `pages/`、禁 `getServerSideProps`/`getStaticProps`、禁 `next/router`、禁引入 Vue。这是把"AI 生成质量"从"选型收益"变成"可门禁的约束"。
8. **子模块顺序**：`frontend` 是 submodule，必须先在子仓库提交并推送，再回主仓库更新 gitlink，否则指针悬空（AGENTS §3.1）。

### 4.3 版本基线

| 依赖 | 版本 | 必要性 |
|---|---|---|
| `next` | **15.5.29（固定 patch，不用 ^）** | 前端框架本体；固定 patch 是为压住 App Router API 漂移 |
| `react` / `react-dom` | **19.3.1** | Next 15 App Router 的运行时；`npm install` 若报 ERESOLVE 即视为基线不成立，需回改本表而非降级重试 |
| `typescript` | `~5.7.2`（沿用） | 类型检查（`next build` 内置） |
| `vitest` / `jsdom` | `^3.2.4` / `^25.0.1`（沿用） | 与 `verify.ps1` 的 `--run` 约定对齐；不升级以免 vitest/vite 主版本冲突 |
| `@types/react` / `@types/react-dom` / `@types/node` | 最新 19.x / 19.x / 24.x | TS 类型；仅开发期 |
| 移除 | `vue`、`@vitejs/plugin-vue`、`vue-tsc`、`@vue/test-utils` | 框架替换后无用，保留会污染 AI 上下文 |

## 5. Alternatives Considered

| 备选 | 否决原因 |
|---|---|
| **Nuxt 3（保留 Vue）** | 全员 React，8 周内学 Vue + Nuxt 吃关键路径；AI 输出的 Vue 版本歧义团队无法自查；Todo 是登录后应用，SSR 收益≈0。仅省一份 spec 改动，不划算 |
| **Next.js 全栈（弃 Spring Boot）** | 总分仅低 0.38（噪声区间），但后端无架构约定（约定强度 3.5/10），AI 每次重写分层；自建 MySQL 8 无法跑 Vercel serverless，"Vercel 部署"卖点失效 |
| **保留 Vue 3 + Vite（不换）** | 零改动，但团队学习成本与 AI 质量两项同时进红区；且拖延后切换成本随业务代码增长 |
| **Jest + `next/jest`** | 破坏 `verify.ps1` 的 `npm test -- --run` 契约，需同步改 Harness，超出"换框架"这一件事 |
| **Pages Router（`next/router` + `getServerSideProps`）** | 训练数据更老、更"经典"，但 Next 15 起官方新特性只进 App Router；且 AI 混写风险更高而非更低 |
| **Next.js 16 / latest 大版本** | 本轮未评估该主版本的实际样本密度与破坏性变更；在 8 周 MVP 上引入未验证主版本属纯风险。升级走独立 change |

## 6. Risks & Rollback

| ID | 风险 | 缓解 | 回滚 |
|---|---|---|---|
| **R1** | 框架替换导致联调路径失效（页面拿不到后端状态） | rewrite 配置 + 任务 3.1 双端点冒烟（`GET /api/health` 与 `GET /`）作为硬门禁 | 主仓库 `git revert` 本 change 提交 + `git submodule update --init`；旧 Vue 骨架仍在 `frontend` 仓库历史中（任务 1.1 记录旧 commit SHA 作为锚点） |
| **R2** | AI 混用 Pages Router 与 App Router，产出 `getServerSideProps` 等失效代码 | 规则文件 `.qoder/rules/30-nextjs-frontend-conventions.md` 锁死写法；spec 增加可 grep 的 ADDED Requirement；构建期报错即反馈 | 无需回滚，规则收紧即可 |
| **R3** | Next 主版本/依赖漂移（`^` 导致下次 install 变行为） | `next` 固定 patch 版本 + `package-lock.json` 提交；升级必须新开 change | 恢复 lockfile 与 `package.json` 即可 |
| **R4** | 子模块指针悬空（子仓库未推送就更新 gitlink） | 任务 1.8 强制顺序：子仓库 commit → push → 主仓库 `git add frontend`；`git submodule status` 校验 | 子仓库 `git reset --soft` 回旧 commit，主仓库重新 `git add frontend` |
| **R5** | 本机 `npm install` 因全局缓存目录无写权限失败（既有实证明 R6） | 保留 `frontend/.npmrc` 指向项目内 `frontend/.npm-cache`，不改全局 ACL | 无需回滚（配置已存在，不改动） |
| **R6** | Node 24 与 Next 15 的兼容性 | Next 15 要求 Node ≥18.18，本机 Node 24 满足；`npm install` + `next build` 为门禁 | 若 `build` 失败，记录实际错误后回改版本基线一节，而非隐式降级 |
| **R7** | 本机端口 5173/8080 被占用 | 端口可配置，README 记录入口；冒烟任务结束必须释放端口 | 换端口并同步 spec/README |
| **R8** | 删除 Vue 文件后误以为"已迁移"而遗漏 `verify.ps1` 仍需 `frontend/node_modules` | 任务 3.2 以 `scripts/verify.ps1` 全绿为唯一验收标准 | 重跑 install |

## 7. Dependencies

- **新增**：`next@15.5.29`、`react@19.3.1`、`react-dom@19.3.1`、`@types/react`、`@types/react-dom`、`@types/node`。
  必要性：React/Next 是本次框架替换的全部目的；类型包是 `next build` 类型检查的前提，仅开发期。
- **移除**：`vue`、`@vitejs/plugin-vue`、`vue-tsc`、`@vue/test-utils`。
  必要性：框架替换后为死依赖，保留会让 AI 在后续任务中生成 Vue 代码。
- **沿用**：`typescript@~5.7.2`、`vitest@^3.2.4`、`jsdom@^25.0.1`（不升级，理由见 §4.2-4）。
- **后端**：无任何新增或变更依赖。
- **不引入**：状态管理、UI 库、组件测试库、ESLint/Prettier 规则集、Docker 相关产物（见 proposal Non-goals）。
