# platform Specification

## Purpose
定义仓库的工程基座：前后端分离的开发期布局、本机固定工具链下的可构建性，以及根级一键验证反馈回路。

## Requirements

### Requirement: 前后端分离的开发期布局
仓库 SHALL 采用 `backend/`（Spring Boot + Maven）与 `frontend/`（Next.js App Router + TypeScript）双目录布局；前端开发服务器 SHALL 监听 5173，并通过 Next.js `rewrites` 将 `/api/:path*` 转发到后端 `http://localhost:8080/api/:path*`；后端 SHALL NOT 为此配置 CORS。

#### Scenario: 后端健康检查
- **WHEN** 后端在本机 JDK 17 下启动
- **THEN** `GET /api/health` 返回 200，响应体包含 `status="UP"`

#### Scenario: 前端通过代理访问后端
- **WHEN** 前端开发服务器（5173）与后端（8080）同时运行
- **THEN** 访问 `http://localhost:5173/api/health` 返回 200，且页面展示后端状态

#### Scenario: 生产构建可容器化
- **WHEN** 执行 `npm --prefix frontend run build`
- **THEN** 构建成功，生成 `frontend/.next/`，且存在 `frontend/.next/standalone/`（`output: 'standalone'` 生效）

### Requirement: 前端框架唯一性
`frontend/` SHALL 仅以 Next.js App Router（React）+ TypeScript 实现；仓库 SHALL NOT 包含 `.vue` 文件、`pages/` 目录，或 Pages Router 专用 API（`getServerSideProps`、`getStaticProps`、`next/router`）；`frontend/package.json` SHALL 以精确版本号声明 `next`（不得使用 `^`、`~` 或 `latest`）。

#### Scenario: 无 Vue 残留
- **WHEN** 检索 `frontend/src` 与 `frontend/app` 目录
- **THEN** 不存在任何 `.vue` 文件，且 `frontend/package.json` 的依赖中不含 `vue`

#### Scenario: 无 Pages Router 残留
- **WHEN** 检索 `frontend/` 源码与目录结构
- **THEN** 不存在 `pages/` 目录，源码中不出现 `getServerSideProps`、`getStaticProps` 或 `next/router`

#### Scenario: Next 主版本固定
- **WHEN** 读取 `frontend/package.json` 的 `dependencies.next`
- **THEN** 其值为精确版本号（形如 `15.5.29`），不含版本范围符号

### Requirement: 前端测试脚本契约
`frontend/package.json` 的 `test` 脚本 SHALL 支持 `npm test -- --run` 形式的一次性执行并返回进程退出码，以适配根级 `scripts/verify.ps1` 的既有调用约定（`--run` 语义由 Vitest 提供）。

#### Scenario: 一次性执行
- **WHEN** 在依赖已安装的前提下运行 `npm --prefix frontend test -- --run`
- **THEN** 测试以非 watch 模式执行完毕并正常退出

#### Scenario: 失败传播退出码
- **WHEN** 任一条测试用例失败
- **THEN** 该命令以非零退出码结束，`scripts/verify.ps1` 判定为 FAILED

### Requirement: 本机固定工具链可构建
后端 SHALL 在本机 JDK 17 + Maven 3.6.1（不升级）环境下完成 `test` 与 `spring-boot:run`；前端 SHALL 在本机 Node 24 + npm 环境下完成 `install` / `build` / `test`。

#### Scenario: Maven 3.6.1 构建
- **WHEN** 执行 `mvn -f backend/pom.xml test`
- **THEN** 构建成功且全部测试通过

#### Scenario: 前端构建与测试
- **WHEN** 执行 `npm --prefix frontend run build` 与 `npm --prefix frontend test -- --run`
- **THEN** 二者均成功退出

### Requirement: 根级一键验证
根目录 `scripts/verify.ps1` SHALL 探测并运行后端与前端测试，任一失败时以非零退出码结束。

#### Scenario: 双端测试通过
- **WHEN** 在 backend 与 frontend 均已就绪的仓库运行 `scripts/verify.ps1`
- **THEN** 输出包含后端与前端两组 PASS，且退出码为 0

#### Scenario: 存在失败
- **WHEN** 任一测试失败
- **THEN** 输出 FAILED 且退出码非 0
