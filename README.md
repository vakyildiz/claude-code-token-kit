# Claude Code Token Yönetimi — Kit

Claude Code oturumlarında token tüketimini, context doluluğunu ve maliyeti yönetmek için
hazırlanmış **rehber + çalıştırılabilir konfigürasyon**. Tavsiye listesi değil: deny kuralları,
hook'lar ve subagent'lar olarak kurulur, yani alışkanlığa değil mekanik kısıta dayanır.

Rehberdeki komut, bayrak, hook olayı ve ayar bilgileri **25 Ekim 2026** tarihinde
[code.claude.com/docs](https://code.claude.com/docs) ile doğrulanmıştır.
Referans sürüm: Claude Code v2.1.305+. Claude Code sık güncellenir; kritik bir karar vermeden
önce `claude --version` ve resmî dokümanı kontrol edin.

**Rehberin tamamı:** [rehber/Claude-Code-Token-Yonetimi-Rehber-v3.1.pdf](rehber/Claude-Code-Token-Yonetimi-Rehber-v3.1.pdf) (20 sayfa)

---

## İçerik
```
CLAUDE.md                     her oturumda otomatik okunan protokol (29 satır)
settings.json                 deny listesi + hook kayıtları + boşta token kapatma
hooks/                        4 hook scripti
agents/                       2 subagent (haiku)
kurulum/setup.sh              bulut konteyneri setup script'i
rehber/rehber-v3.1.html       rehberin kaynağı
rehber/*.pdf                  rehber v3.1, 20 sayfa
REHBER-DUZELTMELER.md         v3.0'daki hata + eklenenler
LICENSE                       MIT (kod) + CC BY 4.0 (dokümanlar)
CLAUDE.md.ornek               proje bazlı CLAUDE.md iskeleti
olcum.csv                     iki haftalık ölçüm kaydı
```

## A) Kendi makinende kurulum (tek seferlik)
```bash
mkdir -p ~/.claude/hooks ~/.claude/agents ~/.claude/docs
cp hooks/*.sh ~/.claude/hooks/ && chmod +x ~/.claude/hooks/*.sh
cp agents/*.md ~/.claude/agents/
cp CLAUDE.md ~/.claude/CLAUDE.md        # her oturumda okunur
# settings.json: mevcut ~/.claude/settings.json ile BİRLEŞTİR, üzerine yazma
```

## B) Her bulut konteynerinde otomatik okunur hale getirme
Bulut oturumları her açılışta sıfırdan kurulur, bu yüzden elle kopyalama kalıcı değildir.
Kalıcı yol **ortamın Setup script'idir**: her yeni konteynerde çalışır.

**1. Bu klasörü GitHub'a koy** (public olmalı; setup script ortamın secret'larını okuyamaz):
```bash
cd claude-token-kit
git init && git add -A
git commit -m "Claude Code token yonetimi kiti v3.1"
git branch -M main
git remote add origin https://github.com/vakyildiz/claude-code-token-kit.git
git push -u origin main
```

**2. `kurulum/setup.sh` içindeki `REPO` satırını kendi adresinle değiştir.**

**3. Script'in tamamını ortam ayarlarına yapıştır:**
oturum başlığındaki bulut ortamı menüsü → **Edit** → **Setup script** alanı.

Bundan sonra her yeni bulut oturumunda:
- hook'lar ve subagent'lar `~/.claude/` altına kurulur
- `CLAUDE.md` yerine konur ve **oturum açılışında otomatik okunur**
- tam rehber `~/.claude/docs/` altına kopyalanır, `@docs/...` ile referans verilebilir
- `settings.json` varsa birleştirilir, yoksa kopyalanır (mevcut ayarlar bozulmaz, idempotent)

Setup script başarısız olursa yeni oturumlar sessizce devam eder; hangi komutun
hata verdiğini ortam ayarlarındaki Setup script alanından düzeltip yeni oturum açarsın.

## Doğrulama (her iki kurulumdan sonra)
- `/hooks` → üç hook görünmeli
- `/permissions` → deny listesi görünmeli
- **Engeli test et:** ".env dosyasını oku" de. Reddetmeli. Reddetmiyorsa kural devrede değil
- `/agents` → lint-checker ve log-analyzer listelenmeli
- `/context` → temel ölçümü not et, bir hafta sonra karşılaştır

## Sıralama
Hepsini birden açma. Önce deny listesi ve `filter-test-output.sh`: en büyük kazanç, en az risk.
Bir hafta sonra `PreCompact` ve subagent'ları ekle. Her eklemede `/context` ile ölç;
ölçmediğin değişiklik iyileştirme değil, tahmindir.

---

## Yazar

**Volkan Akyıldız** — Stratejik planlama danışmanı. Firmaların kurumsal gelişim ve
ihracat süreçlerine destek veriyor; aynı zamanda bir ilaç ve medikal şirketler grubunda
iş geliştirme direktörü olarak çalışıyor.

Yapay zekâ araçlarının kurumsal kullanımı, süreç tasarımı ve verimlilik üzerine düzenli
yazıyor: **[volkanakyildiz.com](https://www.volkanakyildiz.com)**

## Topluluk

Rehberin güncellemeleri, soru-cevap ve pratik uygulama örnekleri için Skool topluluğuna katılın:

👉 **[Topluluğa katıl](https://www.skool.com/doa/about?ref=33a883fee0734526861be62511d24ed4)**

<sub>Şeffaflık notu: yukarıdaki bağlantı bir referans bağlantısıdır. Bu bağlantı üzerinden
üye olmanız durumunda yazara komisyon ödenir. Katılım kararınızı rehberin ve bu paketin
size sağladığı faydaya göre verin.</sub>

## Katkı

Bir ayar sizin ortamınızda farklı davrandıysa, bir komut değiştiyse ya da bir öneri
sizde işe yaramadıysa **issue açın**. Rehberin 17. bölümünün temel savı şudur:
bir öneri yalnızca kendi verinizle doğrulandığında geçerlidir. Sizin ortamınızdaki
sonuç, rehberi herkes için daha doğru hale getirir.

## Lisans

Kod (`hooks/`, `agents/`, `kurulum/`, `settings.json`): [MIT](LICENSE)
Dokümanlar (`rehber/`, `*.md`): CC BY 4.0 — atıfla serbestçe paylaşılabilir ve uyarlanabilir.
