# 候选工具评估（未纳入 v0 自动基线）

产品侧提议保留两个候选：`npx skills`（分发团队 skills）与 Context7（查库文档）。评估结论：**两者都不是 v0 拉齐所需的必选项**，先作为候选记录，按触发条件再接入；接入时仍遵守基线原则（只增不删、凭证不入库、先实测再自动安装）。

| 候选 | 做什么用 | 是否 v0 需要 | 建议 |
|---|---|---|---|
| `npx skills` | 从 Git 仓库 / URL / 本地路径分发 `SKILL.md` 技能包到各 agent（Claude Code / Codex / OpenCode / Cursor 等 78 家） | 否（当前 `skills: []`，还没有团队 skills 要分发） | 保留候选；等第一批团队 skills 出现时接入并实测 |
| Context7（`ctx7` CLI + skill / MCP） | 让 agent 按版本查询最新库文档与代码示例，减少过时 API / 幻觉 | 否（不解决“工具与规范一致”，是可选提效） | 保留候选；建议小范围试用“CLI + skill，Codex 用 remote MCP URL”，确认网络与合规后再决定 |

## 1. `npx skills`

- 来源：Vercel Labs 的 `skills` CLI（npm 包 `skills`，当前 1.12.2，MIT；源码 `vercel-labs/skills`；技能目录 skills.sh）。
- 能力（来自其 README / `--help`）：
  - `npx skills add <source>` 从 GitHub / GitLab / URL / 本地路径安装 `SKILL.md` 技能包；`-g` 全局安装（用户级），默认项目级（`.agents/skills/`，并链接/复制到各 agent 技能目录）。
  - 支持 OpenCode / Claude Code / Codex / Cursor 及其它共 78 家 agent。
  - `skills-lock.json`（内容 hash + git commit 锁定）、`list/check/install/update/remove`、`skills use`（不安装直接用）、`skills find`（skills.sh 搜索）。
  - 默认带匿名 telemetry 与 skills.sh 安全检查；可用 `DISABLE_TELEMETRY=1` / `DO_NOT_TRACK=1` 关闭。
  - 要求 Node.js ≥ 22.20。
- 对团队的价值：团队以后有共享 skills（如发布流程、内部框架用法）时，可以用它统一分发、锁定版本、更新和检查，而不是每个项目/每个人手动拷 `SKILL.md`。与基线 `baseline.yaml` 里预留的 `skills: []` 对齐。
- 风险 / 待验证：
  - 从团队 Git 仓库（GitHub / 内部 GitLab）拉取是否可用、是否需要凭证（不能把 token 写进 URL/仓库）；令牌或内网访问 GitHub / skills.sh 的网络情况。
  - 全局安装会向各 agent 技能目录建链接/复制，是否与既有 skills 冲突、如何幂等卸载需实测。
  - 外部来源技能要审代码/许可，不绕过安全审计（不使用 `--bypass-audit`）。
- 接入触发条件：第一批团队 skills 确定后。接入草案（待实测）：
  ```bash
  npx skills add <团队 skills 仓库或本地路径> -g -a claude-code codex opencode -y
  ```
  并作为 `baseline.yaml` 新基线项纳入 `doctor.sh` / `apply.sh`（检测已装技能、只增不删、先备份）。

## 2. Context7（`ctx7` CLI + skill / MCP）

- 来源：Upstash Context7（context7.com）；npm 包 `ctx7`（CLI，当前 0.13.8）与 `@upstash/context7-mcp`（MCP server）。`ctx7` CLI 需要 Node.js ≥ 22.13。
- 作用：从官方文档 / 源码拉取与版本匹配的最新库文档和代码示例，注入 agent 上下文，减少旧 API / 不存在的 API 幻觉。
- 两种用法：
  - **CLI + Skills（优先）**：`npx ctx7 setup --cli --<agent>` 生成 API key（OAuth）并给对应 agent 安装 skill，引导 agent 调用 `ctx7 library / docs / code / search / get-upgrade-guide` 查询；无需 MCP server。支持 `--claude / --cursor / --opencode / --codex / --gemini / --copilot` 等。
  - **MCP**：远程 URL `https://mcp.context7.com/mcp`，请求头 `Authorization: Bearer YOUR_API_KEY`（也可本地 stdio：`npx -y @upstash/context7-mcp`）。按产品侧意见，**Codex 用 remote MCP URL**。
- 实测（2026-12-23）：`npx ctx7 docs /reactjs/react.dev 'useEffect cleanup'` 未登录也能返回文档（匿名有速率限制）；`ctx7 whoami` 显示未登录；官方建议免费 API key 提高限额。
- 风险 / 待验证：
  - 外部 SaaS：查询会发到 context7.com，需确认合规与网络出站（如受限网络/涉密项目可能不可用）；也支持 `--base-url` 指向自建部署。
  - 每人需要自己的 API key / OAuth 登录，凭证不入库（用环境变量或客户端凭证存储），不写进 baseline / global / 文档示例。
  - 不属于“工具与规范一致”的核心基线；安装 skill / MCP 会改各客户端配置，需要单独设计检测与幂等写入。
- 建议：保留候选，不默认启用；可选试用路径：Claude Code / OpenCode 等用 CLI + skill，Codex 用 remote MCP URL；确认有用且合规后再作为可选基线项（`--dry-run`/手动开启）接入。

## 结论

- v0 基线保持现状：只有 `superpowers` + `global/` 规范，不默认安装以上两项。
- `npx skills`：**有用，但现在不需要**；有团队 skills 分发需求时优先引入。
- Context7：**可选增强，不是必需**；先试用 CLI + skill（Codex remote MCP URL），再决定是否纳入。
