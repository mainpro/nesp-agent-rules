# OpenCode

## 检测（doctor 使用）

- `~/.config/opencode/opencode.jsonc` 或 `opencode.json` 的 `plugin` / `plugins` 含 `superpowers@git+https://github.com/obra/superpowers.git`（也支持 `$XDG_CONFIG_HOME` / `$OPENCODE_CONFIG`）
- 受管区块：`~/.config/opencode/AGENTS.md` 含 `<!-- team-baseline:begin -->`

## 安装（官方 CLI，已在隔离配置验证）

```bash
opencode plugin 'superpowers@git+https://github.com/obra/superpowers.git' -g
```

- 等价于按官方文档在全局配置的 `plugin`（V1）或 `plugins`（V2）里加该项；需要能访问 GitHub
- 已安装则跳过，不覆盖、不禁用已有插件

## 验证

- 重跑 `doctor.sh`；或新开会话让 agent 列出自己的 skills（应能看到 superpowers 的 skills）

## 受管区块

- 用户级指令文件：`~/.config/opencode/AGENTS.md`（新开会话生效，作用于本机所有项目）

## 手动备选

- 按官方说明操作：https://raw.githubusercontent.com/obra/superpowers/refs/heads/main/.opencode/INSTALL.md
