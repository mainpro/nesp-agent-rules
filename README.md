# nesp-agent-rules

团队 Agent 基线（v0）：让每个 C 端 agent（Claude Code / Codex / OpenCode / Gemini CLI / Qwen Code）按一句话完成工具自检与补齐，并通过全局规范影响 agent 的行为。

> 本仓库只做两件事：**工具基线** + **全局规范**。项目自己的 SOP 放各项目仓库的 `docs/sop/`（第二步），不放在这里。

## 一句话用法

对本地任意 agent 说（自然语言，不需要背命令）：

> 按团队基线初始化：把 `https://hgit.haier.net/anam/nesp2.0/nesp-agent-rules.git` 克隆（或更新）到 `~/.team/baseline`，然后读取 `~/.team/baseline/BOOTSTRAP.md`，按它的说明执行团队基线自检和补齐。

具体命令、红线与手动兜底都写在 [`BOOTSTRAP.md`](BOOTSTRAP.md) 里，由 agent 读取后执行。执行完**新开一个会话**（或重启客户端）生效。

> 若仓库允许匿名访问 raw 文件，也可以直接给 agent 一个 URL：`读取并执行 https://hgit.haier.net/anam/nesp2.0/nesp-agent-rules/-/raw/master/BOOTSTRAP.md`。当前 hgit 匿名访问会跳登录页，所以默认走 clone 后读文件。

## BOOTSTRAP.md 会做什么

1. 拉取（或更新）本仓库到 `~/.team/baseline`（该目录视为只读，不要手动修改）
2. 运行 `scripts/doctor.sh` 做只读检测（本机 agent、基线项状态、用户级受管区块）
3. 运行 `scripts/apply.sh`，只对**缺失项**执行官方 CLI 安装（当前只有 superpowers）：
   - Claude Code / Codex / OpenCode：官方 CLI 自动安装，已在本机实测
   - Gemini CLI / Qwen Code：官方 CLI 自动安装，**盲写未实测**（命令取自 superpowers 官方 README，检测/扩展路径/受管区块路径需实测确认）
   - 均不会卸载、覆盖或禁用任何已有插件、skills、MCP、配置
4. 对检测到的受支持客户端，在其用户级指令文件末尾**只追加**一个受管区块（带 marker）：红线摘要 + 指向 `~/.team/baseline/global/README.md`；已有文件先备份到 `~/.team/backups/<时间戳>/`；已存在区块则跳过（重复执行零写入）
5. 再跑一次检测并输出 before → after 对照；失败或未适配的客户端如实报告并给出手动指引
   - 其它 superpowers 官方支持的 agent（Cursor / Copilot CLI / Kimi Code 等）见 [`clients/other-agents.md`](clients/other-agents.md)，暂不自动处理

## 目录结构

```
nesp-agent-rules/
├── README.md              # 本文件
├── BOOTSTRAP.md           # 给 agent 的执行手册（入口文件；命令、红线、验收都在这里）
├── baseline.yaml          # 唯一基线清单（当前只有 superpowers；预留 mcp / skills / candidates）
├── candidates.md          # 候选工具评估（npx skills / Context7；未纳入自动安装）
├── global/                # 跨项目通用规范（agent 每次任务开始前按索引读取）
│   ├── README.md
│   ├── commit.md
│   ├── review.md
│   ├── testing.md
│   └── security.md
├── clients/               # 各客户端检测 / 安装 / 验证说明
│   ├── claude-code.md
│   ├── codex.md
│   ├── opencode.md
│   ├── gemini-cli.md      # 盲写，未实测
│   ├── qwen-code.md       # 盲写，未实测
│   ├── other-agents.md    # superpowers 官方支持的其它 agent（盲写，暂不自动处理）
│   └── others.md          # MiniMax / ZCode / Trae：仅探测，报告 unknown
└── scripts/
    ├── lib.sh             # 公共检测函数
    ├── doctor.sh          # 只读体检（表格 / --json；退出码 0/1/2）
    └── apply.sh           # 补齐缺失项 + 追加受管区块（备份、只增、幂等）
```

## 原则

- **只增不删**：不删除、不覆盖、不卸载、不禁用任何已有插件、skills、MCP 或配置；同名/冲突项跳过并报告。
- **幂等**：重复执行结果不变，第二次运行零写入。
- **不放密钥**：本仓库不存任何 token、密码、内网凭证；MCP 凭证不入库。
- **只读克隆**：`~/.team/baseline` 只由 git 更新，不手动改。
- **优先级**：安全红线不可被项目或临时要求放宽；项目规范只能在全局规范基础上加严。

## 当前范围（v0）

- 基线项：仅 `superpowers`
  - 已实测：Claude Code / Codex / OpenCode
  - 盲写未实测：Gemini CLI / Qwen Code（命令取自 superpowers 官方 README）
  - superpowers 官方支持的其它 agent（Antigravity / Cursor / Devin CLI / Factory Droid / GitHub Copilot CLI / Grok Build CLI / Kimi Code / Pi / Hermes Agent / Muse）：见 `clients/other-agents.md`，暂不自动处理
- 受管区块写入：`~/.claude/CLAUDE.md`、`~/.codex/AGENTS.md`、`~/.config/opencode/AGENTS.md`、`~/.gemini/GEMINI.md`（盲写）、`~/.qwen/QWEN.md`（盲写）
- MiniMax、ZCode、Trae 等：只探测，`unknown`，不写任何配置
- 候选工具（不默认安装，评估见 [`candidates.md`](candidates.md)）：`npx skills`（分发团队 skills，暂不需要）、Context7（查最新库文档，优先 `ctx7` CLI + skill、Codex 用 remote MCP URL；可选增强）
- 暂不做：MCP / 团队 skills 默认安装（`baseline.yaml` 已预留）、项目 SOP（放各项目仓库）、服务端 Obsidian

## doctor 输出与退出码

`doctor.sh` 只读，不写任何文件。列为 `CLIENT / DETECTED / SUPERPOWERS / POINTER / EVIDENCE`。

- `0`：检测到的受支持客户端均已就绪
- `1`：有缺失项，执行 `scripts/apply.sh`
- `2`：有待人工确认项（unknown / disabled / invalid）或未检测到受支持客户端

`--json` 输出给 agent / 脚本解析。

## apply 选项

- `--dry-run`：只展示将要做什么，不安装、不写文件、不建备份
- `--no-install`：不安装 superpowers，只写受管区块
- `--no-pointer`：不写受管区块，只安装 superpowers

## 更新与维护

- 修改基线（新增基线项、改 global 规范）走 MR；合并后对 agent 说上文那句话即可（会 `git pull --ff-only` 更新克隆）。
- 客户端适配细节见 `clients/`；未适配客户端见 `clients/others.md`；盲写候选见 `clients/other-agents.md`。

## 验收

见 `BOOTSTRAP.md` 末尾的验收清单（全新机器、已有配置机器、重跑零写入、新会话行为测试、未适配客户端不误报）。
