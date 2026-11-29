# Design: Spring Boot + Vue 3 前后端开发骨架

## Approach

Monorepo 双目录、双工具链、开发期分离：

```
TestSDD/
├── backend/     Spring Boot 2.7.18 单模块（Maven, Java 17, 端口 8080）
│   ├── pom.xml
│   └── src/main/java/com/testsdd/{Application, HealthController}.java
├── frontend/    Vue 3 + Vite + TS（端口 5173，/api 代理到 8080）
│   ├── package.json / vite.config.ts / tsconfig.json / index.html
│   └── src/{main.ts, App.vue, api/health.ts}
└── scripts/verify.ps1   （扩展为 monorepo 探测）
```

关键决策：
1. **后端单模块**：包级分层（controller 现在只有 1 个类，不预建 service/repository 空壳），模块拆分推迟到边界真实出现（YAGNI）。
2. **健康检查自实现**（`GET /api/health` → `{status:"UP", app, version}`），不引入 Actuator：v1 目的仅是"契约联调点"，少一个依赖少一份升级负担。
3. **前端手写最小工程**（不用 create-vue 模板）：配置可控、无模板噪音，便于被 tasks 精确描述与测试覆盖。
4. **代理而非 CORS**：Vite `server.proxy['/api']` 转发到 8080，后端保持零跨域配置；生产期再按部署形态处理。
5. **版本基线**：Spring Boot **固定 2.7.18**（2.7.x 最后一个公开版本，也是官方兼容 Maven 3.6.1 的版本线；不存在 4.2.0 尝试与降级行为）。代价已知情接受：2.7.x 已 EOL（仅商业渠道有补丁）、`javax.*` 命名空间、Spring Framework 5.3。Java 17（用户指定；2.7.18 官方支持 Java 8–21，满足）；前端依赖以安装时最新稳定版 + `package-lock.json` 锁定。
6. **TDD 顺序**：后端先写 `@SpringBootTest + @AutoConfigureMockMvc` 失败测试；前端先写 Vitest 失败测试；脚本/文档类改动按 config 规则豁免测试，但必须以实际运行验证。

## Alternatives Considered

- 方案B（Maven 多模块 parent+common/api）——否决：greenfield 尚无模块边界，空壳成本 > 收益；A 之后拆模块只是移动目录。
- 方案C（frontend-maven-plugin 单 jar）——否决：构建慢、与"禁用自动下载"约定冲突；A 之后加一个 profile 即可演进。
- React / Thymeleaf ——否决：用户选定 Vue 3；本机已有 Node 24 与 vue 工具链。
- Spring Boot 4.x / 3.x ——否决：官方系统要求 Maven ≥3.6.3，与本机 Maven 3.6.1（不升级）冲突；不存在"先试 4.2.0、失败再降级"的路径，直接固定 2.7.18（用户评审结论）。

## Risks & Rollback

- **R1：Spring Boot 2.7.x 已 EOL（最后公开版本 2.7.18）**——无免费安全补丁，`javax.*` 旧命名空间。
  - 缓解：接受并记录（用户评审结论）；本骨架无数据库、无复杂依赖，暴露面小。
  - **升级路径**：未来若需 Boot 3/4，必须先解决 Maven 版本（升级本机 Maven 或引入 Wrapper），且涉及 `javax.* → jakarta.*` 迁移，应新开 change 评估，不得在本骨架内顺手升级。
  - 回滚：删除 `backend/` 即可，无外部副作用。
- R2：Maven 3.6.1 虽满足 2.7.18 官方要求（≥3.5），仍属老旧版本 → 任务 1.1/1.4 门禁照常执行，失败即停（不存在版本降级分支，只有修复或求助）。
- R3：前端依赖版本漂移 → `package-lock.json` 提交锁定；升级走独立 change。
- R4：端口冲突（8080/5173 被占用）→ 端口均可配置，README 记录修改入口。
- **R5（环境陷阱，已实证）：本机全局 `settings.xml` 含 `jdk-21` profile 且 `activeByDefault=true`**，会向所有构建注入 `maven.compiler.target/source=21`，导致 javac 17 报"无效的目标发行版：21"（实测于任务 1.2 RED 阶段）。对策：`backend/pom.xml` 对 `maven-compiler-plugin` 显式配置 `<source>17</source><target>17</target>`（项目级自包含，**不修改全局 settings.xml**）。
- **R6（环境陷阱，已实证）：本机 npm 全局缓存目录 `D:\nodeJs\node_cache` 当前用户无写权限**，`npm install` 报 OS error -4048（实测于任务 2.1）。对策：仓库根与 `frontend/` 各放 `.npmrc`，将 `cache` 指向项目内 `frontend/.npm-cache`（已加入 .gitignore，含本机绝对路径，属环境适配）；**不改全局目录 ACL**。若日后用户自行修复该目录权限，可删除这两份 .npmrc。

## Dependencies

- 后端：`spring-boot-starter-parent:2.7.18`（固定）、经典坐标 `spring-boot-starter-web`、`spring-boot-starter-test`（scope test）。必要性：骨架唯一目的即提供 HTTP 端点与测试能力，无其他业务依赖。
- 前端：`vue`、`vite`、`@vitejs/plugin-vue`、`typescript`、`vue-tsc`、`vitest`、`@vue/test-utils`、`jsdom`。必要性：框架 + 构建 + 类型检查 + 测试的最小组合；不含路由/状态库。
- 不新增数据库、消息、缓存类依赖（Non-goals）。
