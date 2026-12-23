#!/usr/bin/env bash
# doctor.sh — 只读体检：检测客户端、superpowers、受管区块状态。不写任何文件。
set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=./lib.sh
. "$SCRIPT_DIR/lib.sh"

usage() {
  cat <<'EOF'
用法: doctor.sh [--json]

只读体检：检测本机支持的客户端（Claude Code / Codex / OpenCode，以及盲写支持的 Gemini CLI / Qwen Code）
与基线项 superpowers 的状态、用户级受管区块是否已写入；MiniMax / ZCode / Trae 等仅探测并报 unknown。不写任何文件。

退出码:
  0  检测到的受支持客户端均已就绪
  1  存在缺失项（执行 scripts/apply.sh 补齐）
  2  存在 unknown / disabled / invalid 等需人工确认项，或未检测到受支持客户端

选项:
  --json      输出 JSON
  -h, --help  显示本帮助
EOF
}

JSON=0
for arg in "$@"; do
  case "$arg" in
    --json) JSON=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "未知参数: $arg" >&2; usage >&2; exit 64 ;;
  esac
done

missing=0
unknown=0
supported=0
json_clients=""
sep=""

if [ "$JSON" -eq 0 ]; then
  printf '%-12s %-8s %-11s %-8s %s\n' CLIENT DETECTED SUPERPOWERS POINTER EVIDENCE
fi

for id in $(supported_clients); do
  client_detected "$id" || continue
  supported=$((supported + 1))

  sp="$(superpowers_status "$id")"
  ev="${sp#*|}"
  sp="${sp%%|*}"
  ptr="$(pointer_status "$id")"
  ppath="${ptr#*|}"
  ptr="${ptr%%|*}"

  case "$sp" in
    installed) : ;;
    missing) missing=$((missing + 1)) ;;
    disabled|unknown) unknown=$((unknown + 1)) ;;
  esac
  case "$ptr" in
    present) : ;;
    missing) missing=$((missing + 1)) ;;
    invalid|unknown) unknown=$((unknown + 1)) ;;
  esac

  if [ "$JSON" -eq 0 ]; then
    printf '%-12s %-8s %-11s %-8s %s\n' "$id" yes "$sp" "$ptr" "$ev"
  fi
  json_clients="${json_clients}${sep}{\"id\":\"$id\",\"supported\":true,\"superpowers\":{\"status\":\"$sp\",\"evidence\":\"$ev\"},\"pointer\":{\"status\":\"$ptr\",\"path\":\"$ppath\"}}"
  sep=","
done

for id in $(unsupported_clients); do
  client_detected "$id" || continue
  if [ "$JSON" -eq 0 ]; then
    printf '%-12s %-8s %-11s %-8s %s\n' "$id" yes unknown n/a "仅探测，暂不适配"
  fi
  json_clients="${json_clients}${sep}{\"id\":\"$id\",\"supported\":false,\"superpowers\":{\"status\":\"unknown\",\"evidence\":\"仅探测，暂不适配\"},\"pointer\":{\"status\":\"n/a\",\"path\":\"\"}}"
  sep=","
done

if [ "$supported" -eq 0 ]; then
  code=2
elif [ "$missing" -gt 0 ]; then
  code=1
elif [ "$unknown" -gt 0 ]; then
  code=2
else
  code=0
fi

if [ "$JSON" -eq 1 ]; then
  printf '{"baseline":%s,"clients":[%s],"summary":{"supported_detected":%d,"missing_or_incomplete":%d,"needs_confirmation":%d},"exit_code":%d}\n' \
    "$BASELINE_VERSION" "$json_clients" "$supported" "$missing" "$unknown" "$code"
else
  echo
  if [ "$supported" -eq 0 ]; then
    echo "未检测到受支持的客户端（Claude Code / Codex / OpenCode / Gemini CLI / Qwen Code）；其他 agent 见 clients/other-agents.md。"
  elif [ "$missing" -gt 0 ]; then
    echo "有缺失项：执行 bash \"$SCRIPT_DIR/apply.sh\" 补齐。"
  elif [ "$unknown" -gt 0 ]; then
    echo "有需人工确认项（见上表 unknown / disabled / invalid）。"
  else
    echo "所有检测到的受支持客户端均已就绪。"
  fi
  echo "注意：受管区块写入后需【新开会话 / 重启客户端】才生效。"
fi

exit "$code"
