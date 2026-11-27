import 'package:flutter/material.dart';

import '../models/qr_style.dart';
import '../qr/qr_matrix.dart';
import '../strings.dart';
import '../widgets/qr_preview.dart';

/// Short first-run tour (4 pages). Also reachable from Settings.
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onDone;

  const OnboardingScreen({super.key, required this.onDone});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static final QrMatrix _sample = QrMatrix.build('https://example.com', hasLogo: false);
  static final QrMatrix _small = QrMatrix.build('QR Atölye', hasLogo: false);

  final PageController _pages = PageController();
  int _index = 0;

  static const int _count = 4;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == _count - 1) {
      widget.onDone();
    } else {
      _pages.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Widget _qr(QrMatrix m, QrStyle style, double size) => ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.06),
        child: QrPreview(matrix: m, style: style, size: size),
      );

  Widget _iconBubble(IconData icon, Color bg, Color fg) => Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Icon(icon, size: 48, color: fg),
      );

  Widget _visual(int i, ColorScheme scheme) {
    switch (i) {
      case 0:
        return _qr(_sample, QrStyle.defaults, 200);
      case 1:
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            _qr(
              _small,
              const QrStyle(
                pattern: DataPattern.rounded,
                eye: EyeStyle.rounded,
                fg: Color(0xFF1A237E),
                bg: Color(0xFFFFFFFF),
              ),
              96,
            ),
            _qr(
              _small,
              const QrStyle(
                pattern: DataPattern.fluid,
                eye: EyeStyle.rounded,
                fg: Color(0xFF4A148C),
                bg: Color(0xFFFFF8E1),
                caption: 'Beni tara',
              ),
              120,
            ),
            _qr(
              _small,
              const QrStyle(
                pattern: DataPattern.dots,
                eye: EyeStyle.circle,
                fg: Color(0xFF004D40),
                bg: Color(0xFFFFFFFF),
              ),
              96,
            ),
          ],
        );
      case 2:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _iconBubble(Icons.wifi, scheme.primaryContainer, scheme.onPrimaryContainer),
            const SizedBox(width: 24),
            _iconBubble(Icons.qr_code_scanner, scheme.tertiaryContainer,
                scheme.onTertiaryContainer),
          ],
        );
      default:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _iconBubble(Icons.image_outlined, scheme.secondaryContainer,
                scheme.onSecondaryContainer),
            const SizedBox(width: 16),
            _iconBubble(Icons.wifi_off, scheme.primaryContainer, scheme.onPrimaryContainer),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const titles = [S.tour1Title, S.tour2Title, S.tour3Title, S.tour4Title];
    const texts = [S.tour1Text, S.tour2Text, S.tour3Text, S.tour4Text];
    final last = _index == _count - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: AnimatedOpacity(
                  opacity: last ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: TextButton(
                    onPressed: last ? null : widget.onDone,
                    child: const Text(S.tourSkip),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: _count,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 260,
                        child: Center(child: _visual(i, scheme)),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        titles[i],
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        texts[i],
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Row(
                children: [
                  for (var i = 0; i < _count; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 6),
                      width: i == _index ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _index ? scheme.primary : scheme.outlineVariant,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _next,
                    child: Text(last ? S.tourStart : S.tourNext),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
