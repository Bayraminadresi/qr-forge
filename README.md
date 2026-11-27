<p align="center"><img src="docs/logo.svg" width="120" alt="QR Forge logo"></p>

<h1 align="center">QR Forge</h1>

<p align="center"><b>Create, style and scan QR codes on Android, completely offline.</b></p>

<p align="center"><a href="https://github.com/Bayraminadresi/qr-forge/releases/latest/download/QR-Forge-arm64-v8a.apk"><b>⬇ Download QR-Forge-arm64-v8a.apk</b></a><br>Android 11+ · 18 MB</p>

---

QR Forge turns a link or any text into a QR code the moment you type it. You can make it look the way you want, save or share it as an image, and scan other QR codes with your camera. Everything happens on your phone: the app has **no internet permission**, no ads and no tracking.

## What you can do

**Create**
- Paste a link, type text, or send a link to QR Forge from any app's *Share* menu.
- Make a **Wi-Fi QR**: enter the network name and password, and guests join by scanning it.

**Style**
- 4 patterns: Square, Rounded, Dots, Fluid · 3 corner styles: Square, Rounded, Circle
- Any foreground and background color, with a warning when the contrast is too low to scan
- Your own logo in the center
- A caption frame below the code, like *"Scan me"*
- 4 ready-made templates

**Save and share**
- PNG or JPG in 512, 1024 or 2048 px, or SVG for print at any size
- Saved to your gallery, or shared straight to WhatsApp, e-mail and other apps
- A searchable history of the codes you made

**Scan**
- Read QR codes with the camera: open links, copy text, or see a Wi-Fi network's password

**Also**
- English and Turkish, chosen on first launch
- Light and dark theme that follows your phone
- Share the app itself with friends, even without internet (Quick Share / Bluetooth)

## Privacy
QR Forge cannot connect to the internet: the `INTERNET` permission is not in the app. The only permission it asks for is the camera, and only when you open the scanner. Your links, Wi-Fi passwords, logos and history never leave your device.

## Build from source
Flutter (stable) and the Android SDK are required.

```
flutter pub get
flutter build apk --release --split-per-abi
```

License: MIT
