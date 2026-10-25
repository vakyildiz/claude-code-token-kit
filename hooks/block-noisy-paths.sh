#!/bin/bash
# permissions.deny'a ek mekanik koruma: gurultu dizinlerinden okumayi cikis kodu 2 ile engeller.
# permissions.deny zaten bunu yapiyor; bu hook deny listesini genisletmek
# istemedigin ama dinamik kural gerektiren durumlar icindir (or. boyut esigi).
input=$(cat)
path=$(echo "$input" | jq -r '.tool_input.file_path // empty')
[ -z "$path" ] && echo "{}" && exit 0

case "$path" in
  *node_modules/*|*/dist/*|*/build/*|*.min.js|*.map|*/coverage/*)
    echo "Bu yol token israfi: $path. grep/sed ile hedefli oku." >&2
    exit 2 ;;
esac

# 1500 satirdan buyuk dosyayi tam okumayi engelle
if [ -f "$path" ]; then
  lines=$(wc -l < "$path" 2>/dev/null || echo 0)
  offset=$(echo "$input" | jq -r '.tool_input.offset // empty')
  if [ "$lines" -gt 1500 ] && [ -z "$offset" ]; then
    echo "Dosya $lines satir. Tamamini okuma: grep -n, sed -n '<bas>,<son>p' ya da offset/limit kullan." >&2
    exit 2
  fi
fi
echo "{}"
