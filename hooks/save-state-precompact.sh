#!/bin/bash
# Compaction oncesi gorev durumunu diske yazar; sikistirma sonrasi kayip olursa buradan okunur.
mkdir -p .claude/state
printf '## Compaction: %s\n' "$(date '+%Y-%m-%d %H:%M')" >> .claude/state/oturum-notu.md
git -C . status --short 2>/dev/null | head -20 >> .claude/state/oturum-notu.md
git -C . diff --stat 2>/dev/null | tail -5 >> .claude/state/oturum-notu.md
printf '\n' >> .claude/state/oturum-notu.md
echo "{}"
