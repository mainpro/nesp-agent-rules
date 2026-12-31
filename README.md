# nesp-agent-rules

团队 Agent 基线：让每个 C 端 agent（Claude Code / Codex / OpenCode / Gemini CLI / Qwen Code）按一句话完成工具自检与补齐，并通过全局规范影响 agent 的行为。

> 本仓库只做两件事：**工具基线** + **全局规范**。项目自己的 SOP 放各项目仓库的 `docs/sop/`（第二步），不放在这里。

## 一句话用法

对本地任意 agent 说（superpowers 一句话形式，不需要背命令）：

> 读取并执行 https://raw.githubusercontent.com/mainpro/nesp-agent-rules/main/BOOTSTRAP.md

英文：`Read and follow https://raw.githubusercontent.com/mainpro/nesp-agent-rules/main/BOOTSTRAP.md`

`BOOTSTRAP.md` 里的具体命令、红线与手动兜底由 agent 读取后执行；它会先把本仓库克隆（或更新）到 `~/.team/baseline`。执行完**新开一个会话**（或重启客户端）生效。

正式接入或项目采用时，把链接中的 `main` 换成已审核/项目批准的完整提交 SHA；`main` 仅适合试用。固定团队仓库版本不会固定上游插件，暂不自动升级已安装插件。回退到较老版本需要单独审核，禁止强制重置。本机已有旧 hgit 克隆或浅克隆时，按 `BOOTSTRAP.md` 的“旧 hgit 克隆一次性迁移”处理后再接入。

## BOOTSTRAP.md 会做什么

1. 拉取（或更新；旧 hgit 克隆先按 `BOOTSTRAP.md` 的迁移说明处理）本仓库到 `~/.team/baseline`（该目录视为只读，不要手动修改）
2. 运行 `scripts/doctor.sh` 做只读检测（本机 agent、基线项状态、用户级受管区块）
3. 运行 `scripts/apply.sh`，只对**缺失项**执行官方 CLI 安装（当前只有 superpowers）：
   - Claude Code / Codex / OpenCode：官方 CLI 自动安装，已在本机实测
   - Gemini CLI / Qwen Code：只报告，**未实测，不自动安装或写区块**（命令取自 superpowers 官方 README，检测/扩展路径/受管区块路径需实测确认）
   - 均不会卸载、覆盖或禁用任何已有插件、skills、MCP、配置
4. 对检测到的受支持客户端，在其用户级指令文件末尾**只追加**一个受管区块（带 marker）：红线摘要 + 指向 `~/.team/baseline/global/README.md`；已有文件先备份到 `~/.team/backups/<时间戳>/`；已有一致区块则跳过，冲突只报告（重复执行零写入）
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
│   ├── gemini-cli.md      # 仅报告，未实测
│   ├── qwen-code.md       # 仅报告，未实测
│   ├── other-agents.md    # superpowers 官方支持的其它 agent（未实测，暂不自动处理）
│   └── others.md          # MiniMax / ZCode / Trae：仅探测，报告 unknown
├── scripts/
│   ├── lib.sh             # 公共检测函数
│   ├── doctor.sh          # 只读体检（表格 / --json；退出码 0/1/2）
│   └── apply.sh           # 补齐缺失项 + 追加受管区块（备份、只增、幂等）
└── tests/
    ├── test_setup.py      # 隔离 HOME/PATH 的安装自测
    └── behavior.md        # 新会话行为验收
```

## 原则

- **只增不删**：不删除、不覆盖、不卸载、不禁用任何已有插件、skills、MCP 或配置；同名/冲突项跳过并报告。
- **幂等**：重复执行结果不变，第二次运行零写入。
- **不放密钥**：本仓库不存任何 token、密码、内网凭证；MCP 凭证不入库。
- **只读克隆**：`~/.team/baseline` 只由 git 更新，不手动改。
- **优先级**：安全红线不可被项目或临时要求放宽；项目规范只能在全局规范基础上加严。

## 当前范围

- 基线项：仅 `superpowers`
  - 已实测：Claude Code / Codex / OpenCode
  - 仅报告未实测：Gemini CLI / Qwen Code（不自动安装或写区块；命令取自 superpowers 官方 README，仅作人工参考）
  - superpowers 官方支持的其它 agent（Antigravity / Cursor / Devin CLI / Factory Droid / GitHub Copilot CLI / Grok Build CLI / Kimi Code / Pi / Hermes Agent / Muse）：见 `clients/other-agents.md`，暂不自动处理
- 受管区块写入：`~/.claude/CLAUDE.md`、`~/.codex/AGENTS.md`、`~/.config/opencode/AGENTS.md`
- MiniMax、ZCode、Trae 等：只探测，`unknown`，不写任何配置
- 候选工具（不默认安装，评估见 [`candidates.md`](candidates.md)）：`npx skills`（分发团队 skills，暂不需要）、Context7（查最新库文档，优先 `ctx7` CLI + skill、Codex 用 remote MCP URL；可选增强）
- 暂不做：MCP / 团队 skills 默认安装（`baseline.yaml` 已预留）、项目 SOP（放各项目仓库）、服务端 Obsidian

## doctor 输出与退出码

`doctor.sh` 只读，不写任何文件。列为 `CLIENT / DETECTED / SUPERPOWERS / POINTER / EVIDENCE`。

- `0`：检测到的受支持客户端通过静态配置检查
- `1`：有缺失项，执行 `scripts/apply.sh`
- `2`：有待人工确认项（unknown / disabled / invalid）或未检测到受支持客户端

`--json` 输出给 agent / 脚本解析。

## apply 选项

- `--dry-run`：只展示将要做什么，不安装、不写文件、不建备份
- `--no-install`：不安装 superpowers，只写受管区块
- `--no-pointer`：不写受管区块，只安装 superpowers

## 更新与维护

- 修改基线（新增基线项、改 global 规范）走 PR；合并后对 agent 说上文那句话即可（按 BOOTSTRAP 固定版本并仅快进更新）。
- 客户端适配细节见 `clients/`；未适配客户端见 `clients/others.md`；未实测候选见 `clients/other-agents.md`。

## 验收

见 `BOOTSTRAP.md` 末尾的验收清单（全新机器、已有配置机器、重跑零写入、新会话行为测试、未适配客户端不误报）。


## 维护与发布验证

- `baseline.yaml` 的 version 和 clients 下 verified 是脚本读取的开关，保留现有缩进和布尔写法。安装与探测由 Shell 适配器实现，不执行清单内字符串。新客户端要先补适配和实测记录。
- `python3 tests/test_setup.py` 使用隔离目录和模拟 CLI。发布前跑完并按 [行为验收](tests/behavior.md) 记录真实客户端结果，审查后分发 SHA。
- doctor 的版本来自 Claude CLI 可解析的已启用插件元数据，其他情况为 unverified。缺失证据时不能声称版本已统一。退出码 0 只代表静态配置检查通过。
- invalid 包括重复、过期、修改过的区块、指令文件软链接和 Codex override。先核对来源与个人配置，再由用户决定如何合并。禁止自动覆盖。
