#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

secret_file="${HOME}/.cs-scout-secret"
if [ ! -s "${secret_file}" ]; then
  echo "缺少分析密钥，请先运行 bash .devcontainer/post-create.sh 或重建 Codespace。" >&2
  exit 1
fi

if [ -z "${CS_SCOUT_SECRET_KEY:-}" ]; then
  export CS_SCOUT_SECRET_KEY="$(cat "${secret_file}")"
fi
export CS_SCOUT_HOST="${CS_SCOUT_HOST:-0.0.0.0}"
export CS_SCOUT_PORT="${CS_SCOUT_PORT:-5000}"

mkdir -p "${HOME}/cs-scout-logs"
pid_file="${HOME}/cs-scout-logs/server.pid"

if [ -f "${pid_file}" ] && kill -0 "$(cat "${pid_file}")" 2>/dev/null; then
  echo "CS-Scout 已在运行。"
  exit 0
fi

nohup .venv/bin/python server/web_server.py > "${HOME}/cs-scout-logs/server.log" 2>&1 < /dev/null &
server_pid=$!
echo "${server_pid}" > "${pid_file}"
sleep 2

if ! kill -0 "${server_pid}" 2>/dev/null; then
  echo "CS-Scout 启动失败，日志末尾：" >&2
  tail -n 50 "${HOME}/cs-scout-logs/server.log" >&2 || true
  exit 1
fi

echo "CS-Scout 已启动：http://127.0.0.1:${CS_SCOUT_PORT}"
