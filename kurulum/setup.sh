#!/bin/bash
# Claude Code Token Yonetimi — bulut konteyner setup script'i
# Kullanim: bu dosyanin ICERIGINI ortam ayarlarindaki "Setup script" alanina yapistir.
# Her yeni konteyner acilisinda calisir ve kiti ~/.claude altina kurar.
# NOT: setup script ortamin kayitli degiskenlerini ve secret'larini OKUYAMAZ.
#      Bu yuzden repo public olmali; private ise github erisimini ayrica yapilandir.
set -u

REPO="https://github.com/vakyildiz/claude-code-token-kit.git"   # <-- kendi repo adresini yaz
DEST="$HOME/.claude-token-kit"

echo "[kit] kuruluyor..."

if [ -d "$DEST/.git" ]; then
  git -C "$DEST" pull --quiet || echo "[kit] pull basarisiz, mevcut kopya kullanilacak"
else
  git clone --depth 1 --quiet "$REPO" "$DEST" || { echo "[kit] HATA: klonlanamadi: $REPO"; exit 0; }
fi

mkdir -p "$HOME/.claude/hooks" "$HOME/.claude/agents" "$HOME/.claude/docs"

# 1) Hook scriptleri
cp -f "$DEST"/hooks/*.sh "$HOME/.claude/hooks/" 2>/dev/null && chmod +x "$HOME/.claude/hooks"/*.sh

# 2) Subagent'lar
cp -f "$DEST"/agents/*.md "$HOME/.claude/agents/" 2>/dev/null

# 3) Her oturumda okunan protokol dosyasi  <-- "acilinca okunur" olan kisim burasi
cp -f "$DEST/CLAUDE.md" "$HOME/.claude/CLAUDE.md" 2>/dev/null

# 4) Tam rehber, @referans ile ulasilabilir olsun
cp -f "$DEST"/rehber/*.md "$HOME/.claude/docs/" 2>/dev/null

# 5) settings.json: varsa BIRLESTIR, yoksa kopyala (uzerine yazma)
TARGET="$HOME/.claude/settings.json"
if [ -f "$TARGET" ]; then
  python3 - "$TARGET" "$DEST/settings.json" <<'PY' || echo "[kit] settings birlestirilemedi, elle kontrol et"
import json, sys
cur_p, new_p = sys.argv[1], sys.argv[2]
cur = json.load(open(cur_p)); new = json.load(open(new_p))
# deny listesini birlestir, tekrarlari at
d = cur.setdefault("permissions", {}).setdefault("deny", [])
for r in new.get("permissions", {}).get("deny", []):
    if r not in d: d.append(r)
# hook'lari olay bazinda ekle, ayni komut varsa tekrar ekleme
ch = cur.setdefault("hooks", {})
for ev, groups in new.get("hooks", {}).items():
    lst = ch.setdefault(ev, [])
    existing = json.dumps(lst)
    for g in groups:
        if json.dumps(g) not in existing: lst.append(g)
# env ve tek deger ayarlari: mevcut varsa dokunma
ce = cur.setdefault("env", {})
for k, v in new.get("env", {}).items(): ce.setdefault(k, v)
for k in ("crossSessionInbound",):
    if k in new: cur.setdefault(k, new[k])
json.dump(cur, open(cur_p, "w"), indent=2, ensure_ascii=False)
print("[kit] settings.json birlestirildi")
PY
else
  cp -f "$DEST/settings.json" "$TARGET" && echo "[kit] settings.json kuruldu"
fi

echo "[kit] tamam. Oturumda dogrulama: /hooks, /permissions, /agents, /context"
