# 提交规范（commit）

## 提交前

- 先看 `git status` 和 `git diff`，确认只包含本任务相关改动；无关改动、临时文件、调试代码不提交。
- 不提交任何密钥、token、密码、凭证、`.env` 等敏感内容（见 [security.md](security.md)）。
- 运行受影响范围的测试（见 [testing.md](testing.md)）；不绕过 hooks（除非用户明确同意）。
- 不把用户的未提交改动一起带进提交；需要暂存时只挑本任务文件。

## 分支与同步

- 默认在项目约定的功能分支上提交、推送；不直接向主分支或集成分支提交/推送。项目分支规则更严时以项目为准；提交、推送只在用户明确授权时进行。
- 拉取/同步前先确认工作区干净；冲突解决后要重新跑测试，不能只把冲突标记删掉。
- 不改写已推送的共享历史、不 force push 他人分支；确需 rebase/force push 先征得用户同意。
- 合并前保持分支可构建、可测试；大的重构与行为变更分开提交。

## 提交粒度

- 一个提交做一件事，可独立理解和回滚；避免把重构和行为变更混在一起。
- 代码、测试、相关文档尽量放在同一逻辑提交里；不提交与任务无关的格式化噪音。

## Commit message

格式：`<type>(<scope>): <summary>`（scope 可省略）

- `type`：`feat` / `fix` / `docs` / `refactor` / `test` / `chore` / `perf` / `build` / `ci`
- `summary`：简短祈使句，说清“做了什么”，不超过 72 个字符，句末不加句号
- 需要时在 body 写“为什么”和影响面；破坏性变更写 `BREAKING CHANGE:`
- 关联 issue 可在 footer 写 `Refs: #123` / `Closes: #123`

示例：

```
feat(order): 支持按项目筛选订单列表
fix(login): 修复 token 过期后未跳转登录页
refactor(api): 拆分订单查询与导出逻辑

BREAKING CHANGE: /orders 默认分页大小从 100 改为 20
```

## 禁止

- 未经用户明确同意使用 `--no-verify`、`--no-gpg-sign` 等方式跳过校验。
- 直接向主分支提交未经验证的 WIP。
- 提交自动生成的临时产物、构建目录、个人 IDE 配置（除非项目明确跟踪）。
- 用“fix”“update”“wip”这类无信息量的提交信息。
