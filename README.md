<p align="center"><img src="docs/logo.svg" width="128" alt="QR Forge logo"></p>

# QR Forge

An Android app that turns a link (or any text) into a QR code instantly and **entirely on the device**. Customize the pattern, corners, colors, a center logo and a "Scan me" caption, make Wi-Fi QR codes, scan QR codes with the camera, and save or share the result as PNG, JPG or SVG.

**No internet permission. No ads. No tracking. Open source.**

## Download

Get the APK from the [latest release](https://github.com/Bayraminadresi/qr-forge/releases/latest):

| APK | For | Size |
|---|---|---|
| [**QR-Forge-arm64-v8a.apk**](https://github.com/Bayraminadresi/qr-forge/releases/latest/download/QR-Forge-arm64-v8a.apk) | Almost every phone from the last ~8 years (**pick this one if unsure**) | ~18 MB |
| [QR-Forge-armeabi-v7a.apk](https://github.com/Bayraminadresi/qr-forge/releases/latest/download/QR-Forge-armeabi-v7a.apk) | Older 32-bit phones | ~16 MB |
| [QR-Forge-universal.apk](https://github.com/Bayraminadresi/qr-forge/releases/latest/download/QR-Forge-universal.apk) | Any device (all architectures in one file) | ~50 MB |
| [QR-Forge-x86_64.apk](https://github.com/Bayraminadresi/qr-forge/releases/latest/download/QR-Forge-x86_64.apk) | Emulators / Chromebooks | ~19 MB |

Requires Android 11 or newer. Your phone will ask you to allow installing apps from your browser or file manager the first time.

## Features
- Instant QR generation as you type, with no network requests
- Paste from the clipboard, or send a link from any app via **Share → QR Forge**
- 4 data patterns (Square, Rounded, Dots, Fluid) and 3 eye styles (Square, Rounded, Circle)
- Foreground/background colors (16-color palette + hex input) with low-contrast and inverted-color warnings
- Center logo (error correction automatically switches to level H when a logo is added)
- **"Scan me" frame:** optional caption label below the QR (PNG, JPG and SVG)
- **Wi-Fi QR:** enter network name, password and security (WPA/WEP/open, hidden network); scanning the code joins the network
- **QR scanner:** read QR codes with the camera (open-source ZXing, fully offline); open links, copy text or Wi-Fi passwords, or turn the result into a new QR
- Save or share as PNG or JPG (512 / 1024 / 2048 px) or as a vector SVG; PNG/JPG go to the gallery, SVG uses the system "Save as" dialog (no storage permission)
- On-device history (searchable, can be turned off and cleared)
- **English and Turkish UI:** chosen on the first-run tour (English by default) and changeable in Settings
- **First-run tour** (replayable from Settings) and **Share the app** (link, or the APK itself offline via Quick Share / Bluetooth)
- Material 3 design that follows the system light/dark theme

## Privacy: no internet permission
The release APK's manifest contains **neither** `android.permission.INTERNET` **nor** `android.permission.ACCESS_NETWORK_STATE`. The app cannot make any network request, and it ships no ads, analytics or crash-reporting SDKs. Your links, history and logos never leave the device.

### Verify it yourself
Using `aapt` from the Android SDK `build-tools`:

```
aapt dump permissions QR-Forge-arm64-v8a.apk
```

Expected output (no INTERNET):

```
package: io.github.bayraminadresi.qrforge
permission: io.github.bayraminadresi.qrforge.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
uses-permission: name='io.github.bayraminadresi.qrforge.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
uses-permission: name='android.permission.CAMERA'
```

(`DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` is an app-private permission that Android adds automatically to protect the app's internal broadcasts. `CAMERA` is used only by the QR scanner and is requested the first time you open it.)

The scanner deliberately uses the open-source ZXing library instead of Google ML Kit, because ML Kit pulls in the INTERNET permission.

The project runs this check with a single command (Windows):

```
powershell -File tool\check_permissions.ps1
```

The script builds the release APK and lists its permissions. It prints `FAIL` if INTERNET or ACCESS_NETWORK_STATE is present, otherwise `OK`.

> Note: Flutter adds the INTERNET permission only to the `src/debug` and `src/profile` manifests for development; those never end up in the release APK.

## Building
Requirements: Flutter (stable) and the Android SDK. Minimum Android version: 11 (API 30).

```
flutter pub get
flutter test
flutter build apk --release --split-per-abi
```

APKs are written to `build/app/outputs/flutter-apk/`. Release builds are signed with the key referenced by `android/key.properties` (not in git); without that file they fall back to the debug key.

## Packages used
`qr` (QR matrix), `sqflite`, `path`, `path_provider`, `shared_preferences`, `image_picker`, `gal`, `share_plus`. QR rendering is done by the app's own `CustomPainter`. Android side: `com.journeyapps:zxing-android-embedded` (scanner).

## License
MIT. See [LICENSE](LICENSE).
