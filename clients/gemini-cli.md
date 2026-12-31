# Gemini CLI（仅报告，未实测）

> 说明：脚本对 Gemini CLI 只检测并报告，不自动安装或写区块。以下命令取自 superpowers 官方 README 的 Gemini CLI 段；本机未安装 Gemini CLI，客户端检测、扩展状态与受管区块路径都还**没有在真实 Gemini CLI 上实测**。实测后请修正本文件与 `scripts/lib.sh` 并更新“未实测”标记。

## 检测（doctor 使用）

- 客户端：`gemini` 命令在 PATH 中
- superpowers：`gemini extensions list` 输出含 `superpowers`，或 `~/.gemini/extensions/` 下存在 `superpowers` 扩展目录
- 受管区块：`~/.gemini/GEMINI.md` 含 `<!-- team-baseline:begin -->`

## 安装（官方 CLI，未实测，仅供人工参考）

```bash
gemini extensions install https://github.com/obra/superpowers
```

- 更新：`gemini extensions update superpowers`
- 需要能访问 GitHub；已安装则跳过，不覆盖、不禁用已有扩展

## 验证

- 重跑 `doctor.sh`；或新开会话让 agent 列出自己的 skills（应能看到 superpowers 的 skills）

## 受管区块

- 用户级指令文件：`~/.gemini/GEMINI.md`（未实测假设：Gemini CLI 的全局上下文文件；脚本不写入，新开会话生效）
- 若该版本实际读取其他全局上下文文件，需按实测结果修正

## 手动备选

- 直接执行上面的 `gemini extensions install ...`；失败常见原因是无法访问 GitHub
