# BOOTSTRAP — 团队基线初始化说明（给 agent）

你（agent）收到“按团队基线初始化”或“读取并执行 .../BOOTSTRAP.md”这类指令时，按这里做。所有命令、红线与验收都在本文件里。

## 1. 拉取基线仓库到 `~/.team/baseline`

全新机器直接克隆；已有旧克隆则把 `origin` 切到 GitHub 并更新到 `main`：

```bash
if [ -d ~/.team/baseline/.git ]; then
  git -C ~/.team/baseline remote set-url origin https://github.com/mainpro/nesp-agent-rules.git
  git -C ~/.team/baseline fetch --depth 1 origin main
  git -C ~/.team/baseline checkout -q -B main FETCH_HEAD
else
  git clone --depth 1 https://github.com/mainpro/nesp-agent-rules.git ~/.team/baseline
fi
```

- `~/.team/baseline` 视为只读：只由 git 更新，不要手动修改里面的文件。
- 仓库是公开的，只需本机能访问 GitHub。

## 2. 自检并补齐

```bash
bash ~/.team/baseline/scripts/apply.sh
```

`apply.sh` 做的事（只增不删、幂等）：

1. 检测本机支持的客户端（Claude Code / Codex / OpenCode，以及盲写支持的 Gemini CLI / Qwen Code）与基线项状态
2. 只对缺失的 superpowers 调用各客户端官方 CLI 安装
3. 对检测到的受支持客户端，在其用户级指令文件末尾**只追加**一个带 marker 的受管区块（红线摘要 + 指向 `~/.team/baseline/global/README.md`）；已有文件先备份到 `~/.team/backups/<时间戳>/`；已有区块则跳过
4. 复检并输出 before / after 对照表

如果本机是 superpowers 官方支持清单里的其他 agent（Cursor / GitHub Copilot CLI / Kimi Code / Factory Droid 等），读 `clients/other-agents.md` 按官方命令给用户手动步骤；它们暂不自动处理，不要猜路径或硬改配置。

可选参数：

- 只想先体检、不写入：`bash ~/.team/baseline/scripts/doctor.sh`（只读；加 `--json` 给脚本解析）
- 只看将要做什么：`bash ~/.team/baseline/scripts/apply.sh --dry-run`
- 只安装不写区块：`--no-install` / 只写区块不安装：`--no-pointer`

## 3. 读取输出并向用户汇报

读 `apply.sh` 的输出（或 `doctor.sh --json`），汇报：

- 检测到的客户端与每项 before → after 状态
- 实际执行了什么（安装了哪些插件、写入了哪些受管区块 / 备份路径）
- 还剩什么需要人工（自动安装失败、`unknown` / `disabled` / `invalid` 项）
- 提醒用户：受管区块需**新开会话 / 重启客户端**才生效

## 4. 如果自动安装失败（常见：无法访问 GitHub）

官方 CLI 安装需要访问 GitHub（拉取 superpowers 插件）。

1. 先重试一次；仍失败时如实说“因网络无法拉取 GitHub”。
2. 把对应客户端的手动步骤给用户：
   - **Claude Code**：`claude plugin install superpowers --marketplace obra/superpowers-marketplace -y`；或在 Claude Code 里 `/plugin marketplace add obra/superpowers-marketplace`、`/plugin install superpowers@superpowers-marketplace`
   - **Codex**：`codex plugin marketplace add obra/superpowers`，然后 `codex plugin add superpowers@superpowers-dev`；或在 Codex 里 `/plugins` → 搜 `superpowers` → Install Plugin
   - **OpenCode**：`opencode plugin 'superpowers@git+https://github.com/obra/superpowers.git' -g`；或按官方 https://raw.githubusercontent.com/obra/superpowers/refs/heads/main/.opencode/INSTALL.md
   - **Gemini CLI**（盲写未实测）：`gemini extensions install https://github.com/obra/superpowers`
   - **Qwen Code**（盲写未实测）：`qwen extensions install obra/superpowers`（按提示选择 `superpowers`）
3. 不要伪造成功；不要用未经验证的镜像或脚本替代。

## 5. 红线（不能做）

- 不卸载、不删除、不禁用任何已有插件、skills、MCP 或配置；不覆盖已有文件。
- 不改 `~/.team/baseline` 里的文件；不强制 push、不 reset。
- 不询问、不收集、不写入任何密钥 / token；不把凭证写进配置或仓库。
- 不替用户执行破坏性命令（`rm -rf`、`git reset --hard`、force push 等）。
- 客户端不在支持列表（MiniMax、ZCode、Trae 等）：只报告 `unknown`，不猜路径、不硬改配置。
- 同名 / 冲突项：跳过并报告，不覆盖。

## 6. 生效与验证

- 受管区块写入后，要**新开会话**（或重启客户端）才生效。
- 新会话验证：让 agent 读 `~/.team/baseline/global/README.md` 并说明 commit / testing 要求；能读到并按规范执行即符合预期。

## 验收清单（v0）

1. 全新机器 + 任一受支持 agent + 一句话 → doctor 从 missing 变 installed，退出码 0（半自动 / 失败项如实标注）。
2. 预置已有 skills、MCP、配置的机器跑完仍在；改动前后 diff 无删除。
3. 重复执行零写入，状态不变。
4. 新会话行为测试：给一个小任务（改一行并提交），看 agent 是否主动读 `global/`、按 commit / testing 规范执行。
5. MiniMax / ZCode / Trae 或未识别客户端：`unknown` + 手动指引，不误报、不硬改；其它 superpowers 官方支持的 agent 按 `clients/other-agents.md` 手动处理。
