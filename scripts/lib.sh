#!/usr/bin/env bash
# lib.sh — 公共检测函数（只读）。由 doctor.sh 与 apply.sh source。
# 兼容 macOS 自带 bash 3.2。

[ -n "${HOME:-}" ] || HOME="$(cd ~ && pwd)"

BASELINE_VERSION=1

CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
CODEX_DIR="${CODEX_HOME:-$HOME/.codex}"
OPENCODE_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
GEMINI_DIR="$HOME/.gemini"
QWEN_DIR="$HOME/.qwen"

TEAM_BEGIN_MARK='<!-- team-baseline:begin -->'
TEAM_END_MARK='<!-- team-baseline:end -->'

have() { command -v "$1" >/dev/null 2>&1; }

supported_clients() { printf '%s\n' claude-code codex opencode gemini-cli qwen-code; }
unsupported_clients() { printf '%s\n' minimax zcode trae; }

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

# 盲写：Gemini CLI / Qwen Code 共用扩展检测（优先 CLI 列表，其次扩展目录）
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
    if printf '%s' "$out" | grep -q '"id"'; then
      if have python3; then
        st="$(printf '%s' "$out" | python3 -c '
import json, sys
try:
    data = json.load(sys.stdin)
except Exception:
    sys.exit(0)
found = enabled = False
for x in (data if isinstance(data, list) else []):
    if str(x.get("id", "")).startswith("superpowers@"):
        found = True
        if x.get("enabled", True):
            enabled = True
if found:
    print("installed" if enabled else "disabled")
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
      echo "$st|claude plugin list"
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
      inside && /enabled[[:space:]]*=[[:space:]]*true/ { ok = 1 }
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

# 输出 "status|path"；status: present | missing | invalid
pointer_status() {
  local p
  p="$(pointer_path "$1")" || { echo "unknown|"; return; }
  if [ -f "$p" ]; then
    local b=0 e=0
    grep -Fq "$TEAM_BEGIN_MARK" "$p" && b=1
    grep -Fq "$TEAM_END_MARK" "$p" && e=1
    if [ "$b" -eq 1 ] && [ "$e" -eq 1 ]; then
      echo "present|$p"
    elif [ "$b" -eq 1 ] || [ "$e" -eq 1 ]; then
      echo "invalid|$p"
    else
      echo "missing|$p"
    fi
  else
    echo "missing|$p"
  fi
}
