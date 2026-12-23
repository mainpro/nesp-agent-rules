#!/usr/bin/env bash
# apply.sh — 补齐团队基线：安装缺失的 superpowers + 追加用户级受管区块（只增不删、幂等）
set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BASE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=./lib.sh
. "$SCRIPT_DIR/lib.sh"

GLOBAL_README="$BASE_DIR/global/README.md"
TS="$(date +%Y%m%d-%H%M%S)"
BACKUP_ROOT="$HOME/.team/backups/$TS"

DRY_RUN=0
NO_INSTALL=0
NO_POINTER=0

usage() {
  cat <<'EOF'
用法: apply.sh [--dry-run] [--no-install] [--no-pointer]

补齐团队基线（只增不删、幂等）：
  1) 只读检测（等价 doctor.sh）
  2) 对缺失的 superpowers 调用各客户端官方 CLI 安装
  3) 对检测到的受支持客户端，向用户级指令文件只追加受管区块（已有则跳过，改前备份）
  4) 复检并输出 before / after

选项:
  --dry-run     只展示将要做什么，不安装、不写文件、不建备份
  --no-install  不安装 superpowers，只写受管区块
  --no-pointer  不写受管区块，只安装 superpowers
  -h, --help    显示本帮助
EOF
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --no-install) NO_INSTALL=1 ;;
    --no-pointer) NO_POINTER=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "未知参数: $arg" >&2; usage >&2; exit 64 ;;
  esac
done

managed_block() {
  local readme="$1"
  cat <<EOF
$TEAM_BEGIN_MARK
## 团队基线（必读）

- 每次任务开始前，先读 \`$readme\`，并按其中的索引读取相关规范。
- 团队安全红线不可被项目或临时要求放宽；项目规范只能在全局规范基础上加严。
- 基线由 \`$BASE_DIR\` 的 git 仓库维护，不要手动修改该目录。
$TEAM_END_MARK
EOF
}

print_snapshot() {
  local title="$1" id sp ev pst rev
  echo
  echo "== $title =="
  printf '%-12s %-8s %-11s %-8s %s\n' CLIENT DETECTED SUPERPOWERS POINTER EVIDENCE
  for id in $(supported_clients); do
    client_detected "$id" || continue
    sp="$(superpowers_status "$id")"
    ev="${sp#*|}"
    sp="${sp%%|*}"
    pst="$(pointer_status "$id")"
    rev="${pst#*|}"
    pst="${pst%%|*}"
    printf '%-12s %-8s %-11s %-8s %s\n' "$id" yes "$sp" "$pst" "$ev"
  done
  for id in $(unsupported_clients); do
    client_detected "$id" || continue
    printf '%-12s %-8s %-11s %-8s %s\n' "$id" yes unknown n/a "仅探测，暂不适配"
  done
}

retry_once() {
  "$@" && return 0
  sleep 2
  "$@" && return 0
  sleep 4
  "$@"
}

install_superpowers() {
  local id="$1"
  case "$id" in
    claude-code)
      have claude || { echo "  ! 未找到 claude 命令；手动：见 clients/claude-code.md"; return 1; }
      if retry_once claude plugin install superpowers --marketplace obra/superpowers-marketplace -y --json >/dev/null 2>&1; then
        echo "  + Claude Code: 已执行 claude plugin install superpowers"
        return 0
      fi
      echo "  ! Claude Code 自动安装失败（常见原因：无法访问 GitHub）；手动：claude plugin install superpowers --marketplace obra/superpowers-marketplace -y"
      return 1
      ;;
    codex)
      have codex || { echo "  ! 未找到 codex 命令；手动：见 clients/codex.md"; return 1; }
      if ! codex plugin marketplace list 2>/dev/null | grep -q 'superpowers-dev'; then
        retry_once codex plugin marketplace add obra/superpowers >/dev/null 2>&1 || true
      fi
      if retry_once codex plugin add superpowers@superpowers-dev >/dev/null 2>&1; then
        echo "  + Codex: 已执行 codex plugin add superpowers@superpowers-dev"
        return 0
      fi
      echo "  ! Codex 自动安装失败（常见原因：无法访问 GitHub）；手动：codex plugin marketplace add obra/superpowers && codex plugin add superpowers@superpowers-dev"
      return 1
      ;;
    opencode)
      have opencode || { echo "  ! 未找到 opencode 命令；手动：见 clients/opencode.md"; return 1; }
      if retry_once opencode plugin 'superpowers@git+https://github.com/obra/superpowers.git' -g >/dev/null 2>&1; then
        echo "  + OpenCode: 已执行 opencode plugin ... -g"
        return 0
      fi
      echo "  ! OpenCode 自动安装失败（常见原因：无法访问 GitHub）；手动：opencode plugin 'superpowers@git+https://github.com/obra/superpowers.git' -g"
      return 1
      ;;
    gemini-cli)
      have gemini || { echo "  ! 未找到 gemini 命令；手动：见 clients/gemini-cli.md"; return 1; }
      if retry_once gemini extensions install https://github.com/obra/superpowers </dev/null >/dev/null 2>&1; then
        echo "  + Gemini CLI: 已执行 gemini extensions install ...（盲写，未实测）"
        return 0
      fi
      echo "  ! Gemini CLI 自动安装失败（常见原因：无法访问 GitHub；盲写未实测）；手动：gemini extensions install https://github.com/obra/superpowers"
      return 1
      ;;
    qwen-code)
      have qwen || { echo "  ! 未找到 qwen 命令；手动：见 clients/qwen-code.md"; return 1; }
      if retry_once qwen extensions install obra/superpowers </dev/null >/dev/null 2>&1; then
        echo "  + Qwen Code: 已执行 qwen extensions install obra/superpowers（盲写，未实测）"
        return 0
      fi
      echo "  ! Qwen Code 自动安装失败（可能需要交互选择 superpowers；盲写未实测）；手动：qwen extensions install obra/superpowers 并选择 superpowers"
      return 1
      ;;
  esac
  return 1
}

backup_file() {
  local src="$1" dest
  mkdir -p "$BACKUP_ROOT" || return 1
  dest="$BACKUP_ROOT/$(printf '%s' "$src" | sed 's#^/##; s#/#__#g')"
  cp -p "$src" "$dest" || return 1
  printf '%s' "$dest"
}

append_pointer() {
  local id="$1" p st block bak
  p="$(pointer_path "$id")" || return 1
  st="$(pointer_status "$id")"
  st="${st%%|*}"
  case "$st" in
    present)
      echo "  = $id: 受管区块已存在（$p），跳过"
      return 0
      ;;
    invalid)
      echo "  ! $id: $p 中 marker 不完整，未改动，请人工检查"
      return 1
      ;;
  esac

  if [ "$DRY_RUN" -eq 1 ]; then
    if [ -f "$p" ]; then
      echo "  ~ $id: [dry-run] 将备份并追加受管区块到 $p"
    else
      echo "  ~ $id: [dry-run] 将创建带受管区块的 $p"
    fi
    return 0
  fi

  block="$(managed_block "$GLOBAL_README")"
  if [ -f "$p" ]; then
    bak="$(backup_file "$p")" || { echo "  ! $id: 备份 $p 失败，未改动"; return 1; }
    if [ -s "$p" ]; then
      printf '\n%s\n' "$block" >> "$p"
    else
      printf '%s\n' "$block" > "$p"
    fi
    echo "  + $id: 已追加受管区块到 $p（备份: $bak）"
  else
    mkdir -p "$(dirname "$p")" || { echo "  ! $id: 无法创建目录 $(dirname "$p")"; return 1; }
    printf '%s\n' "$block" > "$p"
    echo "  + $id: 已创建 $p 并写入受管区块"
  fi
  return 0
}

# ---------- main ----------

if [ ! -f "$GLOBAL_README" ]; then
  echo "错误: 未找到 $GLOBAL_README（基线 clone 不完整或路径不对）" >&2
  exit 1
fi

print_snapshot "before"

echo
echo "== actions =="
if [ "$DRY_RUN" -eq 1 ]; then
  echo "（dry-run：不执行安装、不写文件、不建备份）"
fi

for id in $(supported_clients); do
  client_detected "$id" || continue
  sp="$(superpowers_status "$id")"
  sp="${sp%%|*}"
  if [ "$sp" = "installed" ]; then
    echo "  = $id: superpowers 已安装，跳过"
  elif [ "$sp" = "missing" ]; then
    if [ "$NO_INSTALL" -eq 1 ]; then
      echo "  ~ $id: superpowers 缺失（--no-install：跳过安装）"
    elif [ "$DRY_RUN" -eq 1 ]; then
      echo "  ~ $id: [dry-run] 将安装 superpowers"
    else
      install_superpowers "$id" || true
    fi
  elif [ "$sp" = "disabled" ]; then
    echo "  ! $id: superpowers 已安装但被禁用，未改动；请用户确认后再启用"
  else
    echo "  ? $id: superpowers 状态未知，未改动；请人工确认"
  fi
done

if [ "$NO_POINTER" -eq 1 ]; then
  echo "  (--no-pointer：跳过受管区块)"
else
  for id in $(supported_clients); do
    client_detected "$id" || continue
    append_pointer "$id" || true
  done
fi

print_snapshot "after"

remaining=0
for id in $(supported_clients); do
  client_detected "$id" || continue
  sp="$(superpowers_status "$id")"
  sp="${sp%%|*}"
  pst="$(pointer_status "$id")"
  pst="${pst%%|*}"
  if [ "$sp" != "installed" ] || [ "$pst" != "present" ]; then
    remaining=$((remaining + 1))
  fi
done

echo
if [ "$DRY_RUN" -eq 1 ]; then
  echo "dry-run 完成，未写入任何内容。"
  exit 0
fi
if [ "$remaining" -eq 0 ]; then
  echo "完成：检测到的受支持客户端均已安装 superpowers 且已写入受管区块。"
  echo "提示：受管区块需【新开会话 / 重启客户端】后生效。"
  exit 0
else
  echo "未全部完成：仍有 $remaining 个受支持客户端存在未就绪项（见上方 after 表与手动指引）。"
  echo "提示：受管区块需【新开会话 / 重启客户端】后生效。"
  exit 1
fi
