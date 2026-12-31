# Superpowers 官方支持的其它 Agent（未实测，未纳入自动脚本）

下面这些客户端在 superpowers 官方 README（v7.1.0）里有官方安装方式，但本机没有这些客户端，也尚未确认它们的用户级指令入口（受管区块写到哪里）。因此 `doctor.sh` / `apply.sh` **暂不自动处理**，继续保持“不猜路径、不写配置”。

在装有这些客户端的机器上：让 agent 读本文件，按对应官方命令安装 superpowers；受管区块（通用规则）的写入位置需确认该客户端的用户级指令文件后再手动处理；实测通过后，把检测命令、受管区块路径补进 `baseline.yaml` / `scripts/` 并更新本文件。

| 客户端 | 官方安装方式（来自 superpowers README） |
|---|---|
| Antigravity | `agy plugin install https://github.com/obra/superpowers` |
| Cursor | 在 Cursor Agent chat 里 `/add-plugin superpowers`（或在插件市场搜 superpowers） |
| Devin CLI | `devin plugins install obra/superpowers`（更新：`devin plugins update superpowers`） |
| Factory Droid | `droid plugin marketplace add https://github.com/obra/superpowers`；`droid plugin install superpowers@superpowers` |
| GitHub Copilot CLI | `copilot plugin marketplace add obra/superpowers-marketplace`；`copilot plugin install superpowers@superpowers-marketplace` |
| Grok Build CLI | `grok plugin install superpowers@xai-official --trust` |
| Kimi Code | `/plugins install https://github.com/obra/superpowers`（或在 `/plugins` → Marketplace → Superpowers 安装） |
| Pi | `pi install git:github.com/obra/superpowers` |
| Hermes Agent | `hermes plugins install obra/superpowers --enable`（安装后重启 Hermes 会话） |
| Muse | 先 `git clone https://github.com/obra/superpowers.git`，再 `muse plugins install ./superpowers`、`muse plugins approve superpowers`（更新：`muse plugins update superpowers`） |

说明：

- 这些安装命令都来自 superpowers 官方 README，未在本机验证；部分命令是交互式的（Cursor、Kimi Code、Muse 等），需要用户在对应客户端里操作。
- 通用规则入口（受管区块）未逐一确认；不要猜测路径写入，确认后再补进自动脚本。
- 不在 superpowers 官方支持列表里的客户端（MiniMax、ZCode、Trae 等）见 `clients/others.md`。
