# Claude Code

## 检测（doctor 使用）

- `claude plugin list --json` 输出含 `"id": "superpowers@..."`
- 兜底：`~/.claude/plugins/installed_plugins.json` 含 `"superpowers@..."`
- 受管区块：`~/.claude/CLAUDE.md` 含 `<!-- team-baseline:begin -->`

## 安装（官方 CLI，已在隔离配置验证）

```bash
claude plugin install superpowers --marketplace obra/superpowers-marketplace -y --json
```

- 会自动添加 marketplace（若未添加）；需要能访问 GitHub
- 已安装则跳过，不覆盖、不禁用已有插件

## 验证

```bash
claude plugin list --json | grep -i superpowers
```

## 受管区块

- 用户级指令文件：`~/.claude/CLAUDE.md`（新开会话生效，作用于本机所有项目）

## 手动备选

- 在 Claude Code 中：`/plugin marketplace add obra/superpowers-marketplace` → `/plugin install superpowers@superpowers-marketplace`
