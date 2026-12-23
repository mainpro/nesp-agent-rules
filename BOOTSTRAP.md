# BOOTSTRAP — 给执行本基线的 agent

你（agent）收到“初始化 / 执行团队基线”这类指令时，照这里做。

## 做这件事

在终端执行：

```bash
(git -C ~/.team/baseline pull --ff-only 2>/dev/null || git clone --depth 1 https://hgit.haier.net/anam/nesp2.0/nesp-agent-rules.git ~/.team/baseline) && bash ~/.team/baseline/scripts/apply.sh
```

然后读它的输出，向用户汇报：检测到的客户端、每项 before → after、执行了什么、还剩什么需要人工。

## 如果 apply.sh 因网络失败

官方 CLI 安装需要访问 GitHub（拉取 superpowers 插件）。

1. 先重试一次；仍失败时如实说“因网络无法拉取 GitHub”。
2. 把 `clients/<id>.md` 里的手动步骤给用户。
3. 不要伪造成功；不要用未经验证的镜像或脚本替代。

## 红线（不能做）

- 不卸载、不删除、不禁用任何已有插件、skills、MCP 或配置；不覆盖已有文件。
- 不改 `~/.team/baseline` 里的文件；不强制 push、不 reset。
- 不询问、不收集、不写入任何密钥 / token；不把凭证写进配置或仓库。
- 不替用户执行破坏性命令（`rm -rf`、`git reset --hard`、force push 等）。
- 客户端不在支持列表（MiniMax、ZCode 等）：只报告 `unknown`，不猜路径、不硬改配置。
- 同名 / 冲突项：跳过并报告，不覆盖。

## 用户手动备选（如果自动失败）

- **Claude Code**：`claude plugin install superpowers --marketplace obra/superpowers-marketplace -y`；或在 Claude Code 里 `/plugin marketplace add obra/superpowers-marketplace`、`/plugin install superpowers@superpowers-marketplace`
- **Codex**：`codex plugin marketplace add obra/superpowers`，然后 `codex plugin add superpowers@superpowers-dev`；或在 Codex 里 `/plugins` → 搜 `superpowers` → Install Plugin
- **OpenCode**：`opencode plugin 'superpowers@git+https://github.com/obra/superpowers.git' -g`；或按官方 https://raw.githubusercontent.com/obra/superpowers/refs/heads/main/.opencode/INSTALL.md

## 生效与验证

- 受管区块写入后，要**新开会话**（或重启客户端）才生效。
- 新会话验证：让 agent 读 `~/.team/baseline/global/README.md` 并说明 commit / testing 要求；能读到并按规范执行即符合预期。

## 验收清单（v0）

1. 全新机器 + 任一受支持 agent + 一句话 → doctor 从 missing 变 installed，退出码 0（半自动 / 失败项如实标注）。
2. 预置已有 skills、MCP、配置的机器跑完仍在；改动前后 diff 无删除。
3. 重复执行零写入，状态不变。
4. 新会话行为测试：给一个小任务（改一行并提交），看 agent 是否主动读 `global/`、按 commit / testing 规范执行。
5. MiniMax / ZCode 或未识别客户端：`unknown` + 手动指引，不误报、不硬改。
