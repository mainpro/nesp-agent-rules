# Codex

## 检测（doctor 使用）

- `~/.codex/config.toml` 存在 `[plugins."superpowers@superpowers-dev"]` 且 `enabled = true`
- 受管区块：`~/.codex/AGENTS.md` 含 `<!-- team-baseline:begin -->`

## 安装（官方 CLI，已在隔离 `CODEX_HOME` 验证）

```bash
codex plugin marketplace add obra/superpowers
codex plugin add superpowers@superpowers-dev
```

- `codex plugin marketplace list` 已有 `superpowers-dev` 时只需第二条；需要能访问 GitHub
- 已安装则跳过，不覆盖、不禁用已有插件

## 验证

```bash
codex plugin list | grep -i superpowers
```

## 受管区块

- 用户级指令文件：`~/.codex/AGENTS.md`（新开会话生效，作用于本机所有项目）

## 手动备选

- 在 Codex 里输入 `/plugins` → 搜索 `superpowers` → Install Plugin
