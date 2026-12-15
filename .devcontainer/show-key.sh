#!/usr/bin/env bash
set -euo pipefail

secret_file="${HOME}/.cs-scout-secret"
if [ -s "${secret_file}" ]; then
  echo "CS-Scout 分析密钥：$(cat "${secret_file}")"
else
  echo "CS-Scout 分析密钥尚未生成。"
fi
