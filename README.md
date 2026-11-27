<p align="center"><img src="docs/logo.svg" width="128" alt="QR Atölye logo"></p>

# QR Atölye

An Android app that turns a link (or any text) into a QR code instantly and **entirely on the device**. Customize the data pattern, corner (eye) style, colors and an optional center logo, then save it to the gallery as a PNG or share it.

> Screenshots: _(coming soon)_

## Features
- Instant QR generation as you type, with no network requests
- Paste from the clipboard, or send a link from any app via **Share → QR Atölye**
- 4 data patterns (Square, Rounded, Dots, Fluid) and 3 eye styles (Square, Rounded, Circle)
- Foreground/background colors (16-color palette + hex input) with low-contrast and inverted-color warnings
- Center logo (error correction automatically switches to level H when a logo is added)
- Save or share as PNG or JPG (512 / 1024 / 2048 px) or as a vector SVG; type and size pickers sit right on the Create screen
- PNG/JPG go to the gallery album; SVG uses the system "Save as" dialog (no storage permission)
- Material 3 interface that follows the system light/dark theme
- On-device history (searchable, can be turned off and cleared)
- **Wi-Fi QR:** enter network name, password and security (WPA/WEP/open, hidden network); scanning the code joins the network
- **"Scan me" frame:** optional caption label below the QR (PNG, JPG and SVG)
- **First-run tour:** a short 4-page introduction (can be replayed from Settings)
- **Share the app:** send the GitHub link, or the installed APK itself (works offline via Quick Share / Bluetooth)
- **QR scanner:** read QR codes with the camera (open-source ZXing, fully offline); open links, copy text or Wi-Fi passwords, or turn the result into a new QR

The app UI is in Turkish.

## Privacy: no internet permission
The release APK's manifest contains **neither** `android.permission.INTERNET` **nor** `android.permission.ACCESS_NETWORK_STATE`. The app cannot make any network request, and it ships no ads, analytics or crash-reporting SDKs. Your links, history and logos never leave the device.

### Verify it yourself
Using `aapt` from the Android SDK `build-tools`:

```
aapt dump permissions app-release.apk
```

Expected output (no INTERNET):

```
package: com.qratolye.qr_atolye
permission: com.qratolye.qr_atolye.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
uses-permission: name='com.qratolye.qr_atolye.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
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
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk` (~49 MB, contains all three CPU architectures).

For a much smaller download, build one APK per architecture:

```
flutter build apk --release --split-per-abi
```

| APK | Size |
|---|---|
| `app-arm64-v8a-release.apk` (almost all modern phones) | ~17.7 MB |
| `app-armeabi-v7a-release.apk` (older 32-bit phones) | ~15.4 MB |
| `app-x86_64-release.apk` (emulators / Chromebooks) | ~18.8 MB |

## Packages used
`qr` (QR matrix), `sqflite`, `path`, `path_provider`, `shared_preferences`, `image_picker`, `gal`, `share_plus`. QR rendering is done by the app's own `CustomPainter`. Android side: `com.journeyapps:zxing-android-embedded` (scanner).

## License
MIT. See [LICENSE](LICENSE).
