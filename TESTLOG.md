# TESTLOG — QR Atölye

## Otomatik (2026-11-27, geliştirme makinesi)
- `flutter test`: 27 test geçti (stil JSON, matris, editör, kontrast, 12 desen×göz piksel testi).
- `tool/check_permissions.ps1`: `OK` (release'te INTERNET / ACCESS_NETWORK_STATE yok). Geçici INTERNET eklenince `FAIL` + exit 1 — doğrulandı, geri alındı.
- Piksel testi gerçek okuyucu testi DEĞİLDİR; aşağıdaki tablo telefonla doldurulacak.

## Okunabilirlik (T24) — telefonla doldurulacak
Metin: `https://example.com` · Okuyucular: iPhone kamera / Google Lens / Samsung kamera · ✔ / ✘

| # | Desen | Göz | Logo | Renk | iPhone | Lens | Samsung |
|---|---|---|---|---|---|---|---|
| 1 | Kare | Kare | – | siyah/beyaz | | | |
| 2 | Kare | Yuvarlatılmış | – | siyah/beyaz | | | |
| 3 | Kare | Daire | – | siyah/beyaz | | | |
| 4 | Yuvarlak | Kare | – | siyah/beyaz | | | |
| 5 | Yuvarlak | Yuvarlatılmış | – | siyah/beyaz | | | |
| 6 | Yuvarlak | Daire | – | siyah/beyaz | | | |
| 7 | Nokta | Kare | – | siyah/beyaz | | | |
| 8 | Nokta | Yuvarlatılmış | – | siyah/beyaz | | | |
| 9 | Nokta | Daire | – | siyah/beyaz | | | |
| 10 | Akıcı | Kare | – | siyah/beyaz | | | |
| 11 | Akıcı | Yuvarlatılmış | – | siyah/beyaz | | | |
| 12 | Akıcı | Daire | – | siyah/beyaz | | | |
| 13 | Kare | Kare | ✔ | siyah/beyaz | | | |
| 14 | Yuvarlak | Yuvarlatılmış | ✔ | siyah/beyaz | | | |
| 15 | Nokta | Daire | ✔ | siyah/beyaz | | | |
| 16 | Akıcı | Yuvarlatılmış | ✔ | siyah/beyaz | | | |
| 17 | Şablon: Klasik | | – | | | | |
| 18 | Şablon: Yumuşak | | – | | | | |
| 19 | Şablon: Nokta | | – | | | | |
| 20 | Şablon: Akış | | – | | | | |

Okunmayan satır olursa: yalnız ilgili sayıyı değiştir (ör. nokta yarıçapı `0.42m`, logo oranı `0.2`) — `lib/qr/qr_art_painter.dart`.

## Elle kontrol listesi (T01–T23)
- [ ] Uygulama çekmecesinde ad "QR Atölye"; açılınca 3 sekme; telefon koyu temadaysa uygulama koyu.
- [ ] Yapıştır → QR anında; Temizle → boş önizleme ("Önizleme için link yaz"); çok uzun metin → hata metni.
- [ ] Stil: şablon/desen/köşe seçimi önizlemeyi anında değiştirir; Varsayılana dön siyah-beyaz kare.
- [ ] Renk: ön 1A237E + arka FFF8E1 uygulanır; hex C62828 → ön plan kırmızı.
- [ ] Açık gri ön + beyaz arka → "Düşük kontrast"; beyaz ön + siyah arka → "Ters renk".
- [ ] Logo ekle (izin sorulmaz) → ortada görünür; Kaldır → gider.
- [ ] Kaydet → Galeri "QR Atölye" albümü, 1024×1024 PNG; izin sorulmaz.
- [ ] Paylaş → paylaşım menüsü, WhatsApp/Gmail'e görsel eklenir.
- [ ] Aynı QR'ı 2 kez kaydet → geçmişte 1 kayıt; renk değiştirip kaydet → 2 kayıt.
- [ ] Geçmiş: en yeni üstte, arama filtreler, Sil ve Tümünü temizle çalışır.
- [ ] Geçmişte logolu/renkli kayda dokun → Oluştur'da aynı link, stil, logo; satır menüsünden Paylaş çalışır.
- [ ] Ayarlar: boyut 2048 → PNG 2048 px; Geçmişi tut kapalı → yeni kayıt düşmez; Mevcut stili varsayılan yap + yeniden aç → o stil gelir; Kaynak kod → panoya kopyalanır.
- [ ] Chrome'da Paylaş → QR Atölye (uygulama kapalıyken ve açıkken) → link alana gelir, QR görünür.
