# Qwen Code（盲写，未实测）

> 盲写：命令取自 superpowers 官方 README 的 Qwen Code 段；本机未安装 Qwen Code，客户端检测、扩展状态与受管区块路径都还**没有在真实 Qwen Code 上实测**。实测后请修正本文件与 `scripts/lib.sh` 并去掉“盲写”标记。

## 检测（doctor 使用）

- 客户端：`qwen` 命令在 PATH 中
- superpowers：`qwen extensions list` 输出含 `superpowers`，或 `~/.qwen/extensions/` 下存在 `superpowers` 扩展目录
- 受管区块：`~/.qwen/QWEN.md` 含 `<!-- team-baseline:begin -->`

## 安装（官方 CLI，盲写）

```bash
qwen extensions install obra/superpowers
```

- 官方说明：从该仓库安装插件，提示时选择 `superpowers`；非交互环境可能无法完成选择，失败时让用户手动执行并按提示选择
- 更新：`qwen extensions update superpowers`
- 需要能访问 GitHub；已安装则跳过，不覆盖、不禁用已有扩展

## 验证

- 重跑 `doctor.sh`；或新开会话让 agent 列出自己的 skills（应能看到 superpowers 的 skills）

## 受管区块

- 用户级指令文件：`~/.qwen/QWEN.md`（盲写假设：Qwen Code 的全局上下文文件；新开会话生效）
- 若该版本实际读取其他全局上下文文件，需按实测结果修正

## 手动备选

- 执行 `qwen extensions install obra/superpowers` 并在提示中选择 `superpowers`；失败常见原因是无法访问 GitHub
