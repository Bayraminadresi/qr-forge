# TESTLOG — QR Forge

## Automated (2026-11-27, development machine)
- `flutter test`: 27 tests pass (style JSON, matrix, editor state, contrast, 12 pattern × eye pixel tests).
- `tool/check_permissions.ps1`: `OK` (no INTERNET / ACCESS_NETWORK_STATE in release). Temporarily adding INTERNET makes it print `FAIL` and exit 1 — verified, then reverted.
- The pixel test is NOT a real scanner test; the table below is filled in with phones.

## Scannability (T24) — to be filled in with phones
Text: `https://example.com` · Readers: iPhone camera / Google Lens / Samsung camera · ✔ / ✘

| # | Pattern | Eye | Logo | Colors | iPhone | Lens | Samsung |
|---|---|---|---|---|---|---|---|
| 1 | Square | Square | – | black/white | | | |
| 2 | Square | Rounded | – | black/white | | | |
| 3 | Square | Circle | – | black/white | | | |
| 4 | Rounded | Square | – | black/white | | | |
| 5 | Rounded | Rounded | – | black/white | | | |
| 6 | Rounded | Circle | – | black/white | | | |
| 7 | Dots | Square | – | black/white | | | |
| 8 | Dots | Rounded | – | black/white | | | |
| 9 | Dots | Circle | – | black/white | | | |
| 10 | Fluid | Square | – | black/white | | | |
| 11 | Fluid | Rounded | – | black/white | | | |
| 12 | Fluid | Circle | – | black/white | | | |
| 13 | Square | Square | ✔ | black/white | | | |
| 14 | Rounded | Rounded | ✔ | black/white | | | |
| 15 | Dots | Circle | ✔ | black/white | | | |
| 16 | Fluid | Rounded | ✔ | black/white | | | |
| 17 | Template: Classic | | – | | | | |
| 18 | Template: Soft | | – | | | | |
| 19 | Template: Dots | | – | | | | |
| 20 | Template: Flow | | – | | | | |

If a row fails to scan: change only the related number (e.g. dot radius `0.42m`, logo ratio `0.2`) in `lib/qr/qr_art_painter.dart`.

## Manual checklist (T01–T23)
- [ ] The launcher shows "QR Forge"; the app opens with 3 tabs; it opens dark when the phone uses a dark theme.
- [ ] Paste → QR appears instantly; Clear → empty preview; very long text → error message.
- [ ] Style sheet: choosing a template/pattern/eye updates the preview instantly; "Reset to default" returns to black-and-white square.
- [ ] Colors: foreground 1A237E + background FFF8E1 apply; hex C62828 → red foreground.
- [ ] Light gray foreground + white background → low-contrast warning; white foreground + black background → inverted warning.
- [ ] Add logo (no permission prompt) → shown in the center; Remove → gone.
- [ ] Save → 1024×1024 PNG in the "QR Forge" gallery album; no permission prompt.
- [ ] Share → Android share sheet; the image attaches to WhatsApp/Gmail.
- [ ] Saving the same QR twice → 1 history entry; changing the color and saving → 2 entries.
- [ ] History: newest first, search filters, Delete and Clear all work.
- [ ] Tapping a logo/colored history entry → Create tab shows the same link, style and logo; Share from the row menu works.
- [ ] File type PNG / JPG / SVG: JPG lands in the gallery as image/jpeg (verified 2026-11-27, 1024 px); SVG opens the system Save-as dialog (verified opening) and the saved SVG scans; size picker is disabled for SVG.
- [ ] Create screen: export size selector sits right above the Style button; 2048 → 2048 px PNG, choice is remembered after restart.
- [ ] Fresh install → language page (English preselected; choosing Türkçe switches the tour and the app to Turkish; verified opening 2026-11-27) then 4-page tour appears once (Skip / Next / Start); not shown on the next launch; "Show tour again" in Settings replays it (tour pages 1–2 and Skip verified 2026-11-27).
- [ ] Settings > Language: switching English/Türkçe changes every screen immediately and is kept after restart.
- [ ] Settings (sections: History, App, About; no export size, privacy or default-style items): history off → new saves are not added; "Share app" → link or APK (APK share sheet verified 2026-11-27); Source code → copied to clipboard.
- [ ] Wi-Fi mode: name + password + WPA → another phone's camera offers to join the network (also WEP, open, hidden). Wi-Fi payload arriving via Share switches to the Wi-Fi form (verified 2026-11-27). History shows "Wi-Fi: <name>", never the password.
- [ ] Caption: "Beni tara" chip → label appears below the QR; PNG/JPG are 1024 × 1229, SVG shows the text; the QR still scans.
- [ ] Scanner (top-right icon): first use asks for camera permission (prompt verified 2026-11-27); a link offers "Open in browser", a Wi-Fi QR shows name/password with copy; "Edit as QR" loads it into the editor.
- [ ] Chrome Share → QR Forge (app closed and open) → link appears in the field and the QR shows.
