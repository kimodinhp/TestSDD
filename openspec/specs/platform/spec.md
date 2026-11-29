# platform Specification

## Purpose
定义仓库的工程基座：前后端分离的开发期布局、本机固定工具链下的可构建性，以及根级一键验证反馈回路。

## Requirements

### Requirement: 前后端分离的开发期布局
仓库 SHALL 采用 `backend/`（Spring Boot + Maven）与 `frontend/`（Vue 3 + Vite）双目录布局；前端开发服务器 SHALL 将 `/api` 代理到后端 `http://localhost:8080`。

#### Scenario: 后端健康检查
- **WHEN** 后端在本机 JDK 17 下启动
- **THEN** `GET /api/health` 返回 200，响应体包含 `status="UP"`

#### Scenario: 前端通过代理访问后端
- **WHEN** 前端开发服务器（5173）与后端（8080）同时运行
- **THEN** 访问 `http://localhost:5173/api/health` 返回 200，页面展示后端状态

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
