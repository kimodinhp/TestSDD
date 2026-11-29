# openspec/specs — 已生效规范（唯一事实来源）

本目录存放**已实现并验收**的系统行为规范，按业务域（domain）组织：

```
openspec/specs/
└── <domain>/            # 如 auth、billing、ui
    └── spec.md          # 该域的当前规范
```

## 规范格式

```markdown
# <domain> Specification

## Purpose
该域存在的目的与边界（1-3 句）。

## Requirements

### Requirement: 用户可以使用邮箱登录
系统 SHALL 允许已注册用户使用邮箱和密码登录。

#### Scenario: 正确的凭据
- **WHEN** 用户提交有效邮箱与密码
- **THEN** 系统返回登录成功并签发会话

#### Scenario: 错误的密码
- **WHEN** 用户提交错误密码
- **THEN** 系统返回 401 且不泄露账号是否存在
```

## 规则

1. **只记录当前事实**：specs 描述系统"现在是什么样"，不描述"将要做什么"。
2. **变更必须走 changes**：任何对 specs 的修改都先在 `openspec/changes/<change-id>/specs/` 中写增量（ADDED / MODIFIED / REMOVED），经 `/archive` 同步落盘。
3. **可验证**：每个 Requirement 至少一个 Scenario，Scenario 必须可被测试用例直接映射。
4. **禁止手工跳步**：不得绕过 change 流程直接改写本目录（紧急修复后也必须补一次 change 归档）。

## 与代码的关系

- 测试用例命名/注释中可引用 Requirement 名称，保持双向可追溯。
- 代码行为与 spec 不一致时，以 spec 为准修复代码；若确需改行为，走 change 流程。
