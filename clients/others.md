# 其他客户端（暂不适配）

当前只探测存在性，`doctor.sh` 对它们的基线项返回 `unknown`；不猜路径、不写配置、不写受管区块。

> superpowers 官方支持、但尚未实测的其它 harness（Cursor / Copilot CLI / Kimi Code 等）见 [`other-agents.md`](other-agents.md)。

| 客户端 | 当前探测依据 | 已知能力 | 状态 |
|---|---|---|---|
| MiniMax Code | `~/.minimax` 或 `mcode` 命令 | `mcode plugin` 市场、`SKILL.md` 技能、MCP | 未适配（superpowers 无官方安装方式） |
| ZCode（智谱） | `zcode` 命令或常见安装目录 | 官方文档有 Skills / Subagent / MCP / 插件体系 | 未适配 |
| Trae | `trae` 命令或 `~/.trae` / `~/Library/Application Support/Trae` | — | 未适配（superpowers 无官方安装方式） |

待实测其技能目录、superpowers 兼容性及用户级指令入口后，再加入 `baseline.yaml` 与 `scripts/`。
