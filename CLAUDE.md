# Token Yönetimi Protokolü
Bu dosya her oturumda otomatik yüklenir. Kısa tutulmalıdır (200 satır sınırı).
Tam rehber: @docs/token-rehberi-v3.1.md

## Oturum başı
1. `/usage` çalıştır. Footer'da `f to fix` ipucu varsa `f`'ye bas.
2. `/context` ile kimin yer kapladığını gör.
3. Görev tipine göre model seç: haiku (rutin), sonnet (tek dosya), opusplan (çoklu dosya), opus (mimari).
4. Bu oturumda kullanılmayacak MCP ve plugin'leri kapat.

## Çalışma kuralları
- Büyük dosyayı tam okuma. 500+ satır ise `grep -n`, `sed -n '100,200p'`, `head`, `tail` kullan.
- Shell çıktısını kırp: `npm test 2>&1 | tail -30`, `git log --oneline -n 10`.
- Çoklu dosya işi, yeni modül ya da mimari karar: önce plan modu (Shift+Tab).
- Yanlış yöne gidildiyse düzelttirme: Esc, sonra `/rewind`. Geri almak düzeltmekten ucuzdur.
- Aynı dosyayı ikinci kez okuma eğilimi varsa dur, doğrudan referans ver.
- Gürültülü çıktı (büyük log, uzun test) subagent'a devredilir; ana context'e yalnızca özet döner.

## Context eşikleri
- %75 → yönlendirilmiş `/compact`
- %85 → görev durumunu kaydet, sonra `/compact` ya da `/rename` + `/clear`
- %95 → yeni mesaj yok. Durumu kaydet, `/clear`.

## Oturum sonu
`/usage`'ı KAYDET (çünkü `/clear` sayaçları sıfırlar) → `/rename` → `/clear`

# Compact instructions
Aktif görevi, kalan TODO listesini ve son kod değişikliklerini koru.
Keşif adımlarını, test çıktılarını ve okunan dosya içeriklerini at.
