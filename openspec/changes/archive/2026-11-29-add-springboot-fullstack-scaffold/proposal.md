# Change: Spring Boot + Vue 3 前后端开发骨架（方案A）

## Why

TestSDD 目前是 greenfield 仓库（仅 Harness/OpenSpec 骨架，零业务代码）。需要一套"可跑通、可验证、可演进"的前后端分离开发骨架，作为后续所有功能变更的基座：后端 Spring Boot + Maven，前端 Vue 3 + Vite，开发期通过代理联调。同时把根级验证脚本适配到 monorepo 布局，保证 Harness 反馈回路在新结构下继续生效。

约束（已由用户拍板）：
- JDK 目标版本：17
- Maven：**不升级，继续使用本机 3.6.1**
- Spring Boot：**固定使用 2.7.18（唯一版本；不存在 4.2.0 尝试与降级行为）**——它是官方兼容 Maven 3.6.1 的版本线
- 前端：Vue 3；v1 不接数据库；范围仅骨架；交付形态：开发期前后端分离

## What Changes

- 新增 `backend/`：单模块 Maven + Spring Boot 2.7.18（parent），Java 17，包 `com.testsdd`；提供 `GET /api/health`（自实现，不引入 Actuator）；MockMvc 测试
- 新增 `frontend/`：Vue 3 + Vite + TypeScript，开发代理 `/api` → `http://localhost:8080`；`src/api/health.ts` 调用后端；Vitest 测试
- 修改 `scripts/verify.ps1`：支持子目录探测（`backend/pom.xml`、`frontend/package.json`），保留根级探测兼容
- 修改 `.gitignore`：忽略 `backend/target/`、`frontend/node_modules/`、`frontend/dist/`
- 修改 `README.md`（快速开始：启动命令/端口/代理）与 `AGENTS.md`（目录地图补充 backend/frontend）
- 基线提交：当前仓库尚无任何提交，首个任务将 Harness 基线入库

## Impact

- Affected specs: `specs/platform`（新增域：开发布局 / 本机工具链可构建 / 一键验证约定）
- Affected code: 新增 `backend/**`、`frontend/**`；修改 `scripts/verify.ps1`、`.gitignore`、`README.md`、`AGENTS.md`
- Breaking changes: 无（greenfield，无存量代码）

## Non-goals

- 不接数据库/ORM（v1 不引入 JPA/MyBatis/连接池）
- 不含认证授权、登录、业务 CRUD 示例
- 不做 Maven 多模块拆分（方案B）、不做单 jar 集成打包（方案C）
- 不升级本机 Maven，不使用 Maven Wrapper，不修改 Qoder/MAVEN_HOME 等全局环境配置
- 不含 CI/CD、Docker、静态检查（Checkstyle/ESLint 规则集）等工程化附加项
- 前端不引入路由（vue-router）与状态管理（pinia），v1 仅单页
