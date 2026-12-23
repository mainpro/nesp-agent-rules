# 提交规范（commit）

## 提交前

- 只包含本任务相关的改动；无关改动、临时文件、调试代码不提交。
- 不提交任何密钥、token、密码、凭证、`.env` 等敏感内容。
- 运行受影响范围的测试（见 [testing.md](testing.md)）。

## 提交粒度

- 一个提交做一件事，可独立理解和回滚；避免把重构和行为变更混在一起。

## Commit message

格式：`<type>(<scope>): <summary>`（scope 可省略）

- `type`：`feat` / `fix` / `docs` / `refactor` / `test` / `chore` / `perf` / `build` / `ci`
- `summary`：简短祈使句，说清“做了什么”，不超过 72 个字符，句末不加句号
- 需要时在 body 写“为什么”和影响面；破坏性变更写 `BREAKING CHANGE:`

示例：

```
feat(order): 支持按项目筛选订单列表
fix(login): 修复 token 过期后未跳转登录页
```

## 禁止

- 未经用户明确同意使用 `--no-verify` 跳过 hooks。
- 直接向主分支提交未经验证的 WIP。
