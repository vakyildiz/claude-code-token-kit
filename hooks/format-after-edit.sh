#!/bin/bash
# Yazma sonrasi format/lint. Ciktiyi sessize alir: basarili lint context'e girmez.
input=$(cat)
path=$(echo "$input" | jq -r '.tool_input.file_path // empty')
[ -z "$path" ] && echo "{}" && exit 0

case "$path" in
  *.ts|*.tsx|*.js|*.jsx|*.json|*.css|*.md)
    command -v npx >/dev/null && npx --no-install prettier --write "$path" >/dev/null 2>&1 ;;
  *.py)
    command -v ruff >/dev/null && ruff format "$path" >/dev/null 2>&1
    command -v black >/dev/null && black -q "$path" >/dev/null 2>&1 ;;
esac
echo "{}"
