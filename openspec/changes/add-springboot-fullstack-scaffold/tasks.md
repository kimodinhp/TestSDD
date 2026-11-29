# Tasks: add-springboot-fullstack-scaffold

> 执行规则：严格按序；RED → GREEN 证据必须粘贴；每任务完成即提交。
> 脚本/文档类任务按 rule 20 豁免单元测试，但必须以"实际运行输出"作为验证。
> Spring Boot 固定 2.7.18（唯一版本，不存在 4.2.0 或降级分支）；Maven 固定 3.6.1。

## 0. 基线提交

- [x] 0.1 提交 Harness 基线（仓库当前无任何提交）— Files: 现有全部文件；Verify: `git add -A; git commit -m "chore: init AI coding harness"` 后 `git log --oneline` 显示 1 条提交

## 1. 后端骨架（含 Maven 3.6.1 兼容性门禁）

- [x] 1.1 创建 `backend/pom.xml`（parent `spring-boot-starter-parent:2.7.18`，`java.version=17`，依赖：`spring-boot-starter-web` + `spring-boot-starter-test` test scope；另含 `maven-compiler-plugin` 显式 `source/target=17`，规避本机 settings.xml jdk-21 profile 注入 target 21，见 design.md R5）— Files: `backend/pom.xml`；Verify: `mvn -f backend/pom.xml -q -B validate` 输出 BUILD SUCCESS
- [x] 1.2 RED：`backend/src/test/java/com/testsdd/HealthControllerTest.java`（`@SpringBootTest + @AutoConfigureMockMvc`，GET `/api/health` 期望 200 且 JSON `status=UP`）+ `backend/src/main/java/com/testsdd/Application.java`（最小启动类）— Files: 上述 2 个文件；Verify: `mvn -f backend/pom.xml test` 失败：Tests run: 1, Failures: 1, Status expected:<200> but was:<404>（实测为 404 测试失败，非编译失败）
- [x] 1.3 GREEN：实现 `HealthController`（返回 `{status:"UP", app, version}`）+ `application.yml`（端口 8080）— Files: `backend/src/main/java/com/testsdd/HealthController.java`、`backend/src/main/resources/application.yml`；Verify: `mvn -f backend/pom.xml test` 通过（Tests run: 1, Failures: 0, BUILD SUCCESS）
- [x] 1.4 冒烟：`mvn -f backend/pom.xml spring-boot:run` 启动后 `curl http://localhost:8080/api/health` — Verify: HTTP 200，响应 `{"app":"test-sdd-backend","status":"UP","version":"0.1.0"}`，进程已清理（端口释放）
- [x] 1.5 提交 — Commit: `feat(backend): add spring boot skeleton with health endpoint`（实际提交 444363e，7 个文件）

## 2. 前端骨架

- [x] 2.1 手写 `frontend/` 最小工程：`package.json`、`vite.config.ts`（vue 插件 + `/api`→`http://localhost:8080` 代理 + vitest 配置）、`tsconfig.json`、`index.html`、`src/main.ts`、`src/App.vue` 占位（另含根与 frontend 的 `.npmrc` 指向项目内缓存，规避本机 node_cache 不可写，见 design.md R6）— Files: `frontend/**`、`.npmrc`；Verify: `npm --prefix frontend install` 无错误 + `npm --prefix frontend run build` 生成 `frontend/dist`（vite 6.4.6 构建成功）
- [x] 2.2 RED：`frontend/src/api/health.test.ts`（mock fetch，断言 `fetchHealth()` 返回 `{status:"UP"}`；非法响应抛错）— Files: 测试文件；Verify: `npm --prefix frontend test -- --run` 失败：Failed to resolve import "./health"（Test Files 1 failed，exit 1）
- [x] 2.3 GREEN：实现 `src/api/health.ts`（fetch + 类型 + 响应校验）与 `App.vue` 展示后端状态 — Files: `frontend/src/api/health.ts`、`frontend/src/App.vue`；Verify: `npm --prefix frontend test -- --run` 通过（Test Files 1 passed, Tests 3 passed）+ `npm --prefix frontend run build` 通过（vite 6.4.6, built in 672ms）
- [x] 2.4 联调冒烟：后端运行中执行 `npm --prefix frontend run dev`，请求 `http://localhost:5173/api/health` — Verify: 经代理返回 200；实测输出 `BACKEND READY: 8080 / FRONTEND READY: 5173 / PROXY HTTP 200 / {"version":"0.1.0","app":"test-sdd-backend","status":"UP"} / CLEANUP OK: ports 5173/8080 free`
- [x] 2.5 提交 — Commit: `feat(frontend): add vue3 skeleton with backend health check`（实际提交 cbaca73，13 个文件）

## 3. Harness 适配与文档

- [x] 3.1 扩展 `scripts/verify.ps1`：新增探测 `backend/pom.xml`（`mvn -f backend/pom.xml -q -B test`）与 `frontend/package.json`（有 node_modules 时 `npm --prefix frontend test -- --run`，否则 WARN 提示安装）；保留根级探测兼容（另增 Get-NpmCommand 优先解析 npm.cmd，规避本机 npm.ps1 被执行策略拦截）— Files: `scripts/verify.ps1`；Verify: 正常态输出 `PASSED: mvn test (backend)` + `PASSED: npm test (frontend)` + `RESULT: PASS`，exit 0；注入失败探针后输出 `FAILED: npm test (frontend) (exit 1)` + `RESULT: FAIL`，exit 1（探针已删除）
- [x] 3.2 更新 `.gitignore`：`backend/target/`、`frontend/node_modules/`、`frontend/dist/`（另含 `frontend/.npm-cache/`，见 design R6）— Files: `.gitignore`；Verify: `git status --untracked-files=all` 仅剩 `.gitignore`/`tasks.md`/`verify.ps1` 三项修改，无构建/缓存产物
- [x] 3.3 更新文档：`README.md` 快速开始（新增“运行骨架应用”：启动顺序、端口、代理与测试命令、npm.ps1/.npm-cache 注意事项）、`AGENTS.md` 目录地图（backend/frontend + 验证入口说明）— Files: 2 个 md；Verify: 文档命令与 1.4/2.4 实测一致（8080 直连、5173 代理、mvn/npm 测试命令）
- [x] 3.4 提交 — Commit: `chore(harness): adapt verify script and docs to monorepo`（实际提交 aa7dba0，5 个文件）

## 4. 验收

- [x] 4.1 最终验证：`powershell -ExecutionPolicy Bypass -File scripts/verify.ps1` 全绿 + `git status` 干净 — Verify: 输出粘贴至回复，供 /review 与 /verify 使用（实测 `PASSED: mvn test (backend)` + `PASSED: npm test (frontend)` + `RESULT: PASS`，exit 0；工作树提交后干净）
