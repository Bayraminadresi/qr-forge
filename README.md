# QR Atölye

Linki (veya metni) anında, **tamamen cihazda** QR koda çeviren Android uygulaması. Desen, köşe stili, renk ve ortaya logo ile özelleştirilir; PNG olarak galeriye kaydedilir veya paylaşılır.

> Ekran görüntüsü: _(eklenecek)_

## Özellikler
- Yazarken anında QR üretimi, ağ isteği yok
- Panodan yapıştırma ve başka uygulamadan **Paylaş → QR Atölye**
- 4 veri deseni (Kare, Yuvarlak, Nokta, Akıcı), 3 köşe stili (Kare, Yuvarlatılmış, Daire)
- Ön/arka plan rengi (16 renk + hex), düşük kontrast ve ters renk uyarısı
- Ortaya logo (logo eklenince hata düzeltme seviyesi otomatik H)
- 512 / 1024 / 2048 px PNG kaydetme ve paylaşma
- Cihazda geçmiş (aranabilir, kapatılabilir, silinebilir)

## Gizlilik: İnternet izni yok
Release APK'nın manifest'inde `android.permission.INTERNET` ve `android.permission.ACCESS_NETWORK_STATE` **bulunmaz**. Uygulama hiçbir ağ isteği yapamaz; reklam, analitik veya çökme raporlama SDK'sı yoktur. Linkler, geçmiş ve logolar yalnızca cihazda kalır.

### Kendin doğrula
Android SDK `build-tools` içindeki `aapt` ile:

```
aapt dump permissions app-release.apk
```

Beklenen çıktı (INTERNET yok):

```
package: com.qratolye.qr_atolye
permission: com.qratolye.qr_atolye.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
uses-permission: name='com.qratolye.qr_atolye.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
```

(`DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, Android'in uygulama içi yayınları korumak için otomatik eklediği, uygulamanın kendisine ait bir izindir.)

Projede bu kontrol tek komutla yapılır (Windows):

```
powershell -File tool\check_permissions.ps1
```

Script release APK'yı derler, izinleri listeler; INTERNET veya ACCESS_NETWORK_STATE bulursa `FAIL`, yoksa `OK` yazar.

> Not: Flutter, geliştirme için INTERNET iznini yalnızca `src/debug` ve `src/profile` manifest'lerine ekler; bunlar release APK'ya girmez.

## Derleme
Gereksinimler: Flutter (stable), Android SDK. Minimum Android 11 (API 30).

```
flutter pub get
flutter test
flutter build apk --release
```

APK: `build/app/outputs/flutter-apk/app-release.apk`

## Kullanılan paketler
`qr` (QR matrisi), `sqflite`, `path`, `path_provider`, `shared_preferences`, `image_picker`, `gal`, `share_plus`. QR çizimi uygulamanın kendi `CustomPainter`'ı ile yapılır.

## Lisans
MIT — bkz. [LICENSE](LICENSE).
