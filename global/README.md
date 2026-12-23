# 团队全局规范（global）

适用于本团队所有项目、所有客户端 agent（Claude Code / Codex / OpenCode 等）。

## 怎么用

- 每次任务开始前先读本索引，按任务类型读取对应文件；规范都很短，按需读。
- 项目自己的 SOP 在项目仓库的 `docs/sop/`，与全局冲突时：
  - 项目规范**更严** → 按项目；
  - 涉及 [security.md](security.md) 的红线 → 红线不可放宽。
- 本目录由基线仓库维护，修改走 MR；不要在本机 clone 里直接改。

## 索引

| 文件 | 什么时候读 | 关键要求 |
|---|---|---|
| [commit.md](commit.md) | 准备提交、写 commit message 时 | 小步提交；Conventional Commits；不提交密钥/无关文件 |
| [testing.md](testing.md) | 写代码、修 bug、提交前 | 先写失败测试；修 bug 加回归测试；提交前跑相关测试 |
| [review.md](review.md) | 提交前自检、开 PR、回复评审 | 自检 diff；PR 写清 why / 怎么验证；逐条回应评审 |
| [security.md](security.md) | 始终（红线） | 不提交/不打印密钥；不做破坏性操作；不绕过权限 |
