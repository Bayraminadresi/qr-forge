import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/qr_style.dart';
import '../qr/qr_matrix.dart';
import '../services/settings_service.dart';
import '../strings.dart';
import '../widgets/qr_preview.dart';
import '../widgets/tour_kit.dart';

/// First-run tour: welcome and language, four feature pages with drawings, privacy.
/// Also reachable from Settings.
class OnboardingScreen extends StatefulWidget {
  final SettingsService settings;
  final VoidCallback onDone;

  const OnboardingScreen({super.key, required this.settings, required this.onDone});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const MethodChannel _channel = MethodChannel('qr_forge/files');

  Future<void> _setLanguage(AppLang lang) async {
    await widget.settings.setLanguage(lang);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TourScaffold(
      skipLabel: S.tourSkip,
      nextLabel: S.tourNext,
      startLabel: S.tourStart,
      startIcon: Icons.qr_code_2,
      onDone: widget.onDone,
      pages: [
        TourPageData(
          panel: scheme.primaryContainer,
          art: TourAppIconArt(appName: S.appName, channel: _channel),
          title: S.welcomeTitle,
          text: S.welcomeText,
          extra: TourLanguageChoice<AppLang>(
            value: S.lang,
            options: [(AppLang.en, S.langEnglish), (AppLang.tr, S.langTurkish)],
            onChanged: _setLanguage,
          ),
        ),
        TourPageData(panel: scheme.secondaryContainer, art: const _LinkArt(), title: S.tour1Title, text: S.tour1Text),
        TourPageData(panel: scheme.tertiaryContainer, art: const _StylesArt(), title: S.tour2Title, text: S.tour2Text),
        TourPageData(panel: scheme.primaryContainer, art: const _WifiScanArt(), title: S.tour3Title, text: S.tour3Text),
        TourPageData(panel: scheme.secondaryContainer, art: const _SaveArt(), title: S.tour4Title, text: S.tour4Text),
        TourPageData(
          panel: scheme.tertiaryContainer,
          art: TourPrivacyArt(
            chips: [
              (Icons.wifi_off, S.chipNoInternet),
              (Icons.block, S.chipNoAds),
              (Icons.person_off_outlined, S.chipNoAccount),
              (Icons.code, S.chipOpenSource),
            ],
          ),
          title: S.privacyTitle,
          text: S.privacyText,
        ),
      ],
    );
  }
}

// Drawings, each on a 280 x 230 canvas.

final QrMatrix _link = QrMatrix.build('https://example.com', hasLogo: false);
final QrMatrix _small = QrMatrix.build('QR Forge', hasLogo: false);

Widget _qr(QrMatrix m, QrStyle style, double size) => ClipRRect(
  borderRadius: BorderRadius.circular(size * 0.06),
  child: QrPreview(matrix: m, style: style, size: size),
);

Widget _card(Widget child, {double padding = 10}) => Container(
  padding: EdgeInsets.all(padding),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 12, offset: Offset(0, 5))],
  ),
  child: child,
);

/// A pasted link turning into a QR code.
class _LinkArt extends StatelessWidget {
  const _LinkArt();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const TourChip(icon: Icons.link, label: 'example.com'),
        const SizedBox(height: 12),
        const TourArrow(icon: Icons.arrow_downward),
        const SizedBox(height: 12),
        _card(_qr(_link, QrStyle.defaults, 120)),
      ],
    );
  }
}

/// Three codes in different styles.
class _StylesArt extends StatelessWidget {
  const _StylesArt();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _qr(
          _small,
          QrStyle(
            pattern: DataPattern.rounded,
            eye: EyeStyle.rounded,
            fg: const Color(0xFF1A237E),
            bg: const Color(0xFFFFFFFF),
          ),
          80,
        ),
        const SizedBox(width: 10),
        _qr(
          _small,
          QrStyle(
            pattern: DataPattern.fluid,
            eye: EyeStyle.rounded,
            fg: const Color(0xFF4A148C),
            bg: const Color(0xFFFFF8E1),
            caption: S.captionSuggestions.first,
          ),
          112,
        ),
        const SizedBox(width: 10),
        _qr(
          _small,
          QrStyle(
            pattern: DataPattern.dots,
            eye: EyeStyle.circle,
            fg: const Color(0xFF004D40),
            bg: const Color(0xFFFFFFFF),
          ),
          80,
        ),
      ],
    );
  }
}

/// A Wi-Fi card next to a phone scanning a code.
class _WifiScanArt extends StatelessWidget {
  const _WifiScanArt();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _card(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi, size: 34, color: scheme.primary),
              const SizedBox(height: 6),
              const Text(
                'Home Wi-Fi',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1F1F1F)),
              ),
              const SizedBox(height: 8),
              _qr(_small, QrStyle.defaults, 78),
            ],
          ),
          padding: 12,
        ),
        const SizedBox(width: 18),
        TourPhone(
          width: 108,
          height: 196,
          screen: const Color(0xFF2B2B30),
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                _qr(_small, QrStyle.defaults, 62),
                SizedBox(
                  width: 84,
                  height: 84,
                  child: CustomPaint(painter: _CornersPainter(scheme.primaryContainer)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Scanner frame corners.
class _CornersPainter extends CustomPainter {
  final Color color;
  const _CornersPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const l = 18.0;
    final w = size.width;
    final h = size.height;
    for (final (x, y, dx, dy) in [(0.0, 0.0, 1.0, 1.0), (w, 0.0, -1.0, 1.0), (0.0, h, 1.0, -1.0), (w, h, -1.0, -1.0)]) {
      canvas.drawLine(Offset(x, y), Offset(x + dx * l, y), p);
      canvas.drawLine(Offset(x, y), Offset(x, y + dy * l), p);
    }
  }

  @override
  bool shouldRepaint(covariant _CornersPainter oldDelegate) => oldDelegate.color != color;
}

/// A finished code with the save formats and sharing.
class _SaveArt extends StatelessWidget {
  const _SaveArt();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _card(
          _qr(
            _link,
            QrStyle(
              pattern: DataPattern.rounded,
              eye: EyeStyle.rounded,
              fg: const Color(0xFF1A237E),
              bg: const Color(0xFFFFFFFF),
            ),
            118,
          ),
        ),
        const SizedBox(width: 18),
        const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TourChip(icon: Icons.image_outlined, label: 'PNG'),
            SizedBox(height: 8),
            TourChip(icon: Icons.photo_outlined, label: 'JPG'),
            SizedBox(height: 8),
            TourChip(icon: Icons.polyline_outlined, label: 'SVG'),
            SizedBox(height: 8),
            TourChip(icon: Icons.share_outlined, label: '…'),
          ],
        ),
      ],
    );
  }
}
