# Rehber v3.0 → v3.1 Düzeltme Notları
25 Ekim 2026'da code.claude.com/docs ile karşılaştırıldı. Rehberin çoğu birebir doğru.
Aşağıdakiler değişmeli.

## A. DÜZELTİLMESİ GEREKEN HATA (Bölüm 15, Headless tablosu)

Rehberde yazan:
  claude -p "Analiz" --allowedTools "Read"    → "Salt okuma: dosya değiştirilemez"

Bu yanlış ve riskli. `--allowedTools` **izin sormayı atlar**, aracı kaldırmaz.
Model Edit'i yine çağırabilir; yalnızca onay istenir. Salt okuma garantisi vermez.

Doğrusu:
  claude -p "Analiz" --tools "Read"                  # aracı tamamen kaldırır
  claude -p "Analiz" --disallowedTools "Edit,Write"  # deny kuralı
  claude -p "Analiz" --tools "Read" --disallowedTools "mcp__*"   # MCP de kapalı

Not: `--tools` MCP araçlarını etkilemez; MCP'yi de kapatmak için `--disallowedTools "mcp__*"` gerekir.

## B. EKLENMESİ GEREKEN, DOĞRUDAN TASARRUF SAĞLAYAN 6 MADDE

1. `/usage` içinde **`f` kısayolu** (v2.1.305+). Footer'da `f to fix 2 of 3` yazıyorsa
   `f`'ye bas: Claude Code önerilerin uygulayabildiklerini kendisi uygular
   (/effort düşürme, CLAUDE.md kırpma önerisi vb.). Rehberde hiç yok, en hızlı kazanç burada.

2. `/insights` komutu. Son 200 oturumu analiz edip ~/.claude/usage-data/report.html
   üretir: ne üzerinde çalıştığın, yanlış anlaşılan istekler, sürtünme noktaları.
   → Bölüm 17'deki "iki haftalık ölçüm"ün yarısını otomatikleştirir. Elle tablo
   tutmaya devam et ama bunu da haftada bir çalıştır.

3. **Prompt suggestions maliyeti.** Claude her yanıttan sonra, sonraki prompt'u
   önermek için ek bir istek atıyor. Cache okumasıdır, ucuzdur ama sıfır değildir.
   Kullanmıyorsan kapat (interactive-mode ayarları).

4. **`/clear` oturum sayaçlarını sıfırlar** (v2.1.211+). Yani ölçüm kaydını
   `/clear`'dan ÖNCE al. Bölüm 14'teki sıra doğru; Bölüm 17'de bu açıkça yazılmalı.

5. **`/rename` + `/resume`.** Rehber "/clear yaparsan context kaybolur" diyor; eksik.
   `/clear` öncesi `/rename` ile oturuma ad ver, sonra `/resume` ile geri dön.
   Bu, "/compact mı /clear mı" ikilemini büyük ölçüde çözer: adlandır, temizle, gerekirse dön.

6. **`/rewind` ve çift-Esc.** Model yanlış yöne gittiğinde hatayı anlatıp düzelttirmek
   yerine checkpoint'e dön. Yanlış kodu düzeltmek, geri almaktan pahalıdır.

## C. REHBERDE OLMAYAN EN BÜYÜK KALEM: PLUGIN / SKILL / MCP ŞİŞMESİ

Rehber Bölüm 3'te MCP'yi ele alıyor ama **plugin ve skill envanterini** hiç ele almıyor.
Pratikte bugün en büyük sabit context maliyeti bu: her oturum başında onlarca MCP sunucu
adı, yüzlerce skill tanımı ve agent tipi yükleniyor. Tool arama tanımları erteliyor,
**ama sunucu ve skill adları her oturumda yükleniyor** ve bu sabit bir vergi.

Eklenecek bölüm (3.5 — Envanter Disiplini):
  - `/context` ile kimin yer kapladığını gör. İlk bakılacak yer burası.
  - `/plugin manage` ile 30 gündür kullanmadığın her plugin'i kaldır.
  - Kural: bir plugin ayda en az bir kez işe yaramıyorsa silinir, gerektiğinde geri kurulur.
  - MCP yerine CLI tercih et: `gh`, `aws`, `gcloud` sıfır tool tanımı maliyetiyle çalışır.
  - Bağlanamayan / yetkilendirilmemiş MCP sunucuları da adlarıyla yer kaplar. Temizle.

## D. KÜÇÜK EKLEMELER
- Hook'lar yalnızca engellemez: PreToolUse `updatedInput` ile komutu **yeniden yazar**
  (örn. `npm test` → `npm test 2>&1 | grep FAIL | head -100`). Bu, Bölüm 4.5'teki
  "shell çıktısını kısalt" alışkanlığını mekanik hale getirir. Paketteki
  filter-test-output.sh bunu yapıyor.
- `MAX_THINKING_TOKENS=8000` sabit düşünme bütçeli modellerde maliyeti düşürür.
  Adaptive modeller bunu yok sayar; orada `/effort` kullanılır.
- Tipli dillerde **code intelligence plugin**: "go to definition" tek çağrı,
  grep + 3 dosya okuma yerine geçer. Net context tasarrufu.
- Cache TTL 1 saat; `/usage`'daki `Prompt cache (main)` satırı artık miss'in
  muhtemel nedenini de yazıyor (`likely cause: tool definitions changed`).
- Pro/Max'te `/usage` Session bloğundaki dolar rakamı **faturalama için anlamsızdır**;
  plan çubuklarına bak. Rehberin $13/gün verisi kurumsal API dağıtımı ortalamasıdır,
  abonelik kullanıcısı için referans değil. Bölüm 1'de bu ayrım bir cümleyle netleşmeli.
