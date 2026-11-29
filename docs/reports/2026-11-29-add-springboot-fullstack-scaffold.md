# add-springboot-fullstack-scaffold

- 日期: 2026-11-29
- 类型: change
- 关联: openspec/changes/archive/2026-11-29-add-springboot-fullstack-scaffold/（已归档）

## 结果（Outcome）

交付"方案A"前后端开发骨架：`backend/`（Spring Boot 2.7.18 + Java 17 + Maven 3.6.1，`GET /api/health` → `{status:"UP", app, version}`）与 `frontend/`（Vue 3 + Vite 6 + TS 5 + Vitest 3，`/api` 代理到 8080，页面展示后端状态）。`scripts/verify.ps1` 扩展为 monorepo 双端探测并包含失败门禁；`.gitignore` / `README.md` / `AGENTS.md` 适配新布局。`openspec/specs/platform/spec.md` 成为 platform 域首个已生效规范（3 Requirement / 6 Scenario）。

## 证据（Evidence）

- 后端测试: `mvn -f backend/pom.xml test` → Tests run: 1, Failures: 0, BUILD SUCCESS（RED 阶段曾为 404 断言失败）
- 前端测试: `npm --prefix frontend test -- --run` → Test Files 1 passed, Tests 3 passed
- 前端构建: `npm --prefix frontend run build` → vue-tsc + vite 6.4.6 成功
- 联调冒烟: 后端 8080 + 前端 5173 同时运行，`http://localhost:5173/api/health` → HTTP 200 `{"version":"0.1.0","app":"test-sdd-backend","status":"UP"}`；用户手动打开页面确认 UP；进程与端口已清理
- 一键验证: `scripts/verify.ps1` → `PASSED: mvn test (backend)` + `PASSED: npm test (frontend)` + `RESULT: PASS`，exit 0；注入失败探针验证过 `FAILED` + exit 1 路径
- 独立代码评审（372e51c..HEAD）: 0 Critical / 0 High / 2 Medium / 4 Low
- 提交: `372e51c`（基线）`444363e`（backend）`cbaca73`（frontend）`aa7dba0`（harness 适配）`b5e1794`（tasks 收尾）+ 归档提交

## 关键决策（Decisions）

- **Spring Boot 固定 2.7.18（唯一版本）**：官方兼容 Maven 3.6.1 的版本线；否决 Boot 4.x/3.x（要求 Maven ≥3.6.3，与"不升级 Maven"冲突），不存在"先试 4.2 再降级"路径；已知接受 2.7.x EOL 风险（升级须新开 change 并做 javax→jakarta 迁移）
- **健康检查自实现、不引入 Actuator**：v1 仅需契约联调点，少一个依赖
- **代理而非 CORS**：Vite `server.proxy['/api']` → 8080，后端零跨域配置
- **前端手写最小工程**：不用 create-vue 模板，配置可被 tasks 精确描述
- **单模块后端**：无 service/repository 空壳（YAGNI）

## 偏差与后续（Deviations & Follow-ups）

- 偏差（均已先更新产物再继续，记录于 design.md R5/R6 与 tasks.md）：① 本机全局 settings.xml 的 jdk-21 profile 注入 target 21 → pom 显式 source/target 17；② npm 全局缓存目录不可写 → 根与 frontend 的 `.npmrc` 指向项目内 `frontend/.npm-cache`；③ npm.ps1 被执行策略拦截 → 全程 `npm.cmd`，verify.ps1 增 `Get-NpmCommand`；④ vitest ^2.1.8 升级 ^3.2.4（vite 6 类型兼容）
- 后续建议（来自 /verify 评审，尚未实施，需各自开 change）：
  - `improve-frontend-verify-gate`：verify.ps1 前端分支追加 `run build`（消除 App.vue 类型/编译错误在"一键验证"下的假绿），并补 App.vue 组件测试（`@vue/test-utils` 当前零使用）
  - `normalize-npm-lockfile-registry`：package-lock.json 213 个 resolved 指向 registry.npmmirror.com；二选一：官方源重生成 lock，或 `.npmrc` 显式声明 registry 并在 design 记录"依赖源"决策
  - 可选 Low：health 的 app/version 改配置注入（`@Value` + BuildProperties）消除双事实源；Vite `strictPort: true` 防端口静默漂移；design 补 R7（npm.ps1 执行策略）并修正 verify.ps1 注释引用
