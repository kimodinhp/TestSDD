# openspec/changes — 在途变更

每个 change 是一个独立文件夹，包含"为什么改、改成什么样、怎么改、改后规范是什么"。

```
openspec/changes/
├── <change-id>/                    # kebab-case，如 add-dark-mode
│   ├── proposal.md                 # 为什么做、改什么、影响面、Non-goals
│   ├── design.md                   # 技术方案、备选与取舍、风险
│   ├── tasks.md                    # 实施清单（2-5 分钟粒度，TDD 顺序）
│   └── specs/
│       └── <domain>/spec.md        # 规格增量（ADDED/MODIFIED/REMOVED）
└── archive/
    └── YYYY-MM-DD-<change-id>/     # 验收完成后整体归档
```

## 最小工作流

1. `/propose <change-id>` 创建本目录全套产物 → **等待人工评审**。
2. `/apply <change-id>` 按 tasks.md 逐项 TDD 实施，完成一项勾选一项。
3. `/review` + `/verify <change-id>` 双重门禁。
4. `/archive <change-id>` 同步增量到 `openspec/specs/` 并移入 `archive/`。

## 规格增量格式（specs/<domain>/spec.md）

```markdown
# <domain> Specification Delta（change: <change-id>）

## ADDED Requirements

### Requirement: 用户可以使用邮箱登录
...SHALL...

#### Scenario: 正确的凭据
- **WHEN** ...
- **THEN** ...

## MODIFIED Requirements

### Requirement: 会话有效期
（完整写出修改后的新版本）

## REMOVED Requirements

### Requirement: 旧版短信登录
**Reason**: 下线原因
```

## 规则

- change-id 全小写 kebab-case，仓库内唯一；已归档的 id 不复用。
- proposal 未获用户确认前不得进入 apply。
- 一个 change 只做一件事；拆分过大需求为多个 change，按依赖排序实施。
- 实施中若偏离计划：先更新产物，再继续代码。
