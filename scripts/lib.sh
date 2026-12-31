#!/usr/bin/env bash
# lib.sh — 公共检测函数（只读）。由 doctor.sh 与 apply.sh source。
# 兼容 macOS 自带 bash 3.2。

[ -n "${HOME:-}" ] || HOME="$(cd ~ && pwd)"

BASE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
MANIFEST="$SCRIPT_DIR/../baseline.yaml"
BASELINE_VERSION="$(awk '/^version: [0-9]+$/ { print $2 }' "$MANIFEST")"
[ "$BASELINE_VERSION" = 2 ] || { echo "基线版本缺失或不支持" >&2; exit 64; }

# 只接受固定缩进、单个 superpowers 项的布尔开关。未知格式不授予写权限。
verified_clients="$(awk '
  /^  - id: / { plugin = ($3 == "superpowers"); clients = 0 }
  /^    [^ ]/ { clients = plugin && $1 == "clients:" }
  clients && /^      [a-z-]+:/ { id = substr($1, 1, length($1)-1) }
  clients && /^        verified: true *(#.*)?$/ { print id }
' "$MANIFEST")"

CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
CODEX_DIR="${CODEX_HOME:-$HOME/.codex}"
OPENCODE_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
GEMINI_DIR="$HOME/.gemini"
QWEN_DIR="$HOME/.qwen"

TEAM_BEGIN_MARK='<!-- team-baseline:begin -->'
TEAM_END_MARK='<!-- team-baseline:end -->'

have() { command -v "$1" >/dev/null 2>&1; }

list_clients() {
  local id
  for id in claude-code codex opencode gemini-cli qwen-code; do
    if printf '%s\n' "$verified_clients" | grep -Fxq "$id"; then
      if [ "$1" = verified ]; then echo "$id"; fi
    elif [ "$1" = manual ]; then
      echo "$id"
    fi
  done
}
supported_clients() { list_clients verified; }
unsupported_clients() { list_clients manual; printf '%s\n' minimax zcode trae; }

client_detected() {
  case "$1" in
    claude-code) have claude || [ -d "$CLAUDE_DIR" ] ;;
    codex)       have codex || [ -d "$CODEX_DIR" ] ;;
    opencode)    have opencode || [ -d "$OPENCODE_CONFIG_DIR" ] ;;
    gemini-cli)  have gemini ;;
    qwen-code)   have qwen ;;
    minimax)     have mcode || [ -d "$HOME/.minimax" ] ;;
    zcode)       have zcode || [ -d "$HOME/.zcode" ] || [ -d "$HOME/Library/Application Support/ZCode" ] ;;
    trae)        have trae || [ -d "$HOME/.trae" ] || [ -d "$HOME/Library/Application Support/Trae" ] ;;
    *) return 1 ;;
  esac
}

pointer_path() {
  case "$1" in
    claude-code) echo "$CLAUDE_DIR/CLAUDE.md" ;;
    codex)       echo "$CODEX_DIR/AGENTS.md" ;;
    opencode)    echo "$OPENCODE_CONFIG_DIR/AGENTS.md" ;;
    gemini-cli)  echo "$GEMINI_DIR/GEMINI.md" ;;
    qwen-code)   echo "$QWEN_DIR/QWEN.md" ;;
    *) return 1 ;;
  esac
}

# 输出 "status|evidence"；status: installed | missing | disabled | unknown
superpowers_status() {
  case "$1" in
    claude-code) _sp_claude ;;
    codex)       _sp_codex ;;
    opencode)    _sp_opencode ;;
    gemini-cli)  _sp_extension gemini "$GEMINI_DIR" "Gemini CLI" ;;
    qwen-code)   _sp_extension qwen "$QWEN_DIR" "Qwen Code" ;;
    *) echo "unknown|" ;;
  esac
}

# 仅报告（未实测）：Gemini CLI / Qwen Code 共用扩展检测（优先 CLI 列表，其次扩展目录）
_sp_extension() {
  local cli="$1" dir="$2" label="$3" out f
  if have "$cli"; then
    out="$("$cli" extensions list 2>/dev/null || true)"
    if printf '%s' "$out" | grep -qi 'superpowers'; then
      echo "installed|$cli extensions list"
      return
    fi
    if [ -n "$out" ]; then
      echo "missing|$cli extensions list"
      return
    fi
  fi
  for f in "$dir/extensions/superpowers" "$dir/extensions/superpowers"@*; do
    if [ -e "$f" ]; then
      echo "installed|$f"
      return
    fi
  done
  if have "$cli" || [ -d "$dir" ]; then
    echo "missing|$dir（未发现 superpowers 扩展）"
  else
    echo "unknown|未检测到 $label"
  fi
}

_sp_claude() {
  local out f="$CLAUDE_DIR/plugins/installed_plugins.json" st=""
  if have claude; then
    out="$(claude plugin list --json 2>/dev/null || true)"
    if printf '%s' "$out" | grep -Eq '^[[:space:]]*\[[[:space:]]*\][[:space:]]*$'; then
      echo "missing|claude plugin list"
      return
    fi
    if printf '%s' "$out" | grep -q '"id"'; then
      if have python3; then
        st="$(printf '%s' "$out" | python3 -c '
import json, sys
try:
    data = json.load(sys.stdin)
except Exception:
    sys.exit(0)
found = enabled = False
version = "unverified"
for x in (data if isinstance(data, list) else []):
    if str(x.get("id", "")).startswith("superpowers@"):
        found = True
        if x.get("enabled", True):
            enabled = True
            import re
            if re.fullmatch(r"[0-9]+[.][0-9]+[.][0-9]+", str(x.get("version"))):
                version = x["version"]
if found:
    print("installed|claude plugin list|" + version if enabled else "disabled")
else:
    print("missing")
' 2>/dev/null)"
      fi
      if [ -z "$st" ]; then
        if printf '%s' "$out" | grep -Eq '"id"[[:space:]]*:[[:space:]]*"superpowers@'; then
          st="installed"
        else
          st="missing"
        fi
      fi
      case "$st" in
        installed\|*) echo "$st" ;;
        *) echo "$st|claude plugin list" ;;
      esac
      return
    fi
  fi
  if [ -f "$f" ]; then
    if grep -Eq '"superpowers@[^"]*"[[:space:]]*:' "$f"; then
      echo "installed|$f"
    else
      echo "missing|$f"
    fi
  else
    echo "unknown|claude CLI 不可用且未找到 $f"
  fi
}

_sp_codex() {
  local f="$CODEX_DIR/config.toml"
  if [ -f "$f" ] && grep -Eq '^\[plugins\."superpowers@' "$f"; then
    if awk '
      /^\[plugins\."superpowers@/ { inside = 1; next }
      /^\[/ { inside = 0 }
      inside && /^[[:space:]]*enabled[[:space:]]*=[[:space:]]*true[[:space:]]*(#.*)?$/ { ok = 1 }
      END { exit(ok ? 0 : 1) }
    ' "$f"; then
      echo "installed|$f"
    else
      echo "disabled|$f"
    fi
    return
  fi
  if have codex; then
    echo "missing|$f"
  elif [ -f "$f" ]; then
    echo "missing|$f"
  else
    echo "unknown|Codex 配置目录存在但未找到 codex 命令与 config.toml"
  fi
}

_sp_opencode() {
  local f found=0 files=""
  for f in "$OPENCODE_CONFIG_DIR/opencode.jsonc" "$OPENCODE_CONFIG_DIR/opencode.json" ${OPENCODE_CONFIG:+"$OPENCODE_CONFIG"}; do
    [ -n "$f" ] && [ -f "$f" ] || continue
    case " $files " in *" $f "*) continue ;; esac
    files="$files $f"
    if grep -q 'superpowers@' "$f"; then
      echo "installed|$f"
      return
    fi
    found=1
  done
  if [ "$found" -eq 1 ]; then
    echo "missing|$files"
  elif have opencode || [ -d "$OPENCODE_CONFIG_DIR" ]; then
    echo "missing|$OPENCODE_CONFIG_DIR（无 opencode 配置）"
  else
    echo "unknown|未检测到 OpenCode"
  fi
}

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

# 仅完整、唯一且正文一致的区块算生效候选。冲突一律留给用户处理。
pointer_status() {
  local p actual expected
  p="$(pointer_path "$1")" || { echo "unknown|"; return; }
  if [ -L "$p" ] || { [ -e "$p" ] && { [ ! -f "$p" ] || [ ! -r "$p" ]; }; } ||
     { [ "$1" = codex ] && [ -s "$CODEX_DIR/AGENTS.override.md" ]; }; then
    echo "invalid|$p"
  elif [ ! -f "$p" ] || ! grep -Fq 'team-baseline:' "$p"; then
    echo "missing|$p"
  else
    expected="$(managed_block "$(cd "$SCRIPT_DIR/.." && pwd)/global/README.md")"
    actual="$(sed -n '/team-baseline:begin/,/team-baseline:end/p' "$p")"
    if [ -f "$BASE_DIR/global/README.md" ] && [ "$(grep -Fc 'team-baseline:' "$p")" = 2 ] && [ "$actual" = "$expected" ]; then
      echo "present|$p"
    else
      echo "invalid|$p"
    fi
  fi
}
