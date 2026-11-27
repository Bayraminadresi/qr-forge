import 'package:material_ui/material_ui.dart';

import '../models/qr_style.dart';
import '../qr/qr_matrix.dart';
import '../services/settings_service.dart';
import '../strings.dart';
import '../widgets/qr_preview.dart';

/// First-run tour: a language page (English by default) and 4 feature pages.
/// Also reachable from Settings.
class OnboardingScreen extends StatefulWidget {
  final SettingsService settings;
  final VoidCallback onDone;

  const OnboardingScreen({
    super.key,
    required this.settings,
    required this.onDone,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static final QrMatrix _sample = QrMatrix.build(
    'https://example.com',
    hasLogo: false,
  );
  static final QrMatrix _small = QrMatrix.build('QR Forge', hasLogo: false);

  final PageController _pages = PageController();
  int _index = 0;

  /// Page 0 is the language choice, pages 1–4 are the tour, page 5 is privacy.
  static const int _count = 6;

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
        duration: Duration(milliseconds: 300),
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
              QrStyle(
                pattern: DataPattern.rounded,
                eye: EyeStyle.rounded,
                fg: Color(0xFF1A237E),
                bg: Color(0xFFFFFFFF),
              ),
              96,
            ),
            _qr(
              _small,
              QrStyle(
                pattern: DataPattern.fluid,
                eye: EyeStyle.rounded,
                fg: Color(0xFF4A148C),
                bg: Color(0xFFFFF8E1),
                caption: S.captionSuggestions.first,
              ),
              120,
            ),
            _qr(
              _small,
              QrStyle(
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
            _iconBubble(
              Icons.wifi,
              scheme.primaryContainer,
              scheme.onPrimaryContainer,
            ),
            SizedBox(width: 24),
            _iconBubble(
              Icons.qr_code_scanner,
              scheme.tertiaryContainer,
              scheme.onTertiaryContainer,
            ),
          ],
        );
      default:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _iconBubble(
              Icons.image_outlined,
              scheme.secondaryContainer,
              scheme.onSecondaryContainer,
            ),
            SizedBox(width: 16),
            _iconBubble(
              Icons.wifi_off,
              scheme.primaryContainer,
              scheme.onPrimaryContainer,
            ),
          ],
        );
    }
  }

  /// Smaller illustrations on short (landscape) screens so the text and choices stay visible.
  double _visualHeight(BuildContext context) =>
      (MediaQuery.sizeOf(context).height * 0.3).clamp(90.0, 260.0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final titles = [S.tour1Title, S.tour2Title, S.tour3Title, S.tour4Title];
    final texts = [S.tour1Text, S.tour2Text, S.tour3Text, S.tour4Text];
    final last = _index == _count - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.all(8),
                child: AnimatedOpacity(
                  opacity: last ? 0 : 1,
                  duration: Duration(milliseconds: 200),
                  child: TextButton(
                    onPressed: last ? null : widget.onDone,
                    child: Text(S.tourSkip),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: _count,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => i == 0
                    ? _languagePage(theme, scheme)
                    : i == _count - 1
                        ? _privacyPage(theme, scheme)
                        : _tourPage(i - 1, theme, scheme, titles, texts),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Row(
                children: [
                  for (var i = 0; i < _count; i++)
                    AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      margin: EdgeInsets.only(right: 6),
                      width: i == _index ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? scheme.primary
                            : scheme.outlineVariant,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  Spacer(),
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

  /// Last tour page: what the app does to keep data private.
  Widget _privacyPage(ThemeData theme, ColorScheme scheme) {
    final points = <(IconData, String)>[
      (Icons.wifi_off, S.privacyNoInternet),
      (Icons.block, S.privacyNoTracking),
      (Icons.lock_outline, S.privacyLocal),
      (Icons.link, S.privacyDirect),
      (Icons.photo_camera_outlined, S.privacyPermissions),
      (Icons.code, S.privacyOpenSource),
    ];
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 28, vertical: 8),
      child: Column(
        children: [
          _iconBubble(
            Icons.verified_user_outlined,
            scheme.primaryContainer,
            scheme.onPrimaryContainer,
          ),
          SizedBox(height: 16),
          Text(
            S.privacyTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          SizedBox(height: 8),
          Text(
            S.privacyIntro,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 16),
          Card.filled(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  for (final (icon, text) in points)
                    ListTile(
                      dense: true,
                      leading: Icon(icon, color: scheme.primary),
                      title: Text(text, style: theme.textTheme.bodyMedium),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _languagePage(ThemeData theme, ColorScheme scheme) {
    Widget option(AppLang lang, String label) {
      final selected = S.lang == lang;
      return Card(
        elevation: 0,
        color: selected
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? scheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          leading: Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          ),
          title: Text(label, style: theme.textTheme.titleMedium),
          onTap: () async {
            await widget.settings.setLanguage(lang);
            setState(() {});
          },
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Column(
        children: [
          SizedBox(height: 24),
          SizedBox(
            height: _visualHeight(context) * 0.75,
            child: Center(
              child: _iconBubble(
                Icons.translate,
                scheme.primaryContainer,
                scheme.onPrimaryContainer,
              ),
            ),
          ),
          Text(
            S.languageTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          SizedBox(height: 8),
          Text(
            S.languageText,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 24),
          option(AppLang.en, S.langEnglish),
          SizedBox(height: 8),
          option(AppLang.tr, S.langTurkish),
        ],
      ),
    );
  }

  Widget _tourPage(
    int i,
    ThemeData theme,
    ColorScheme scheme,
    List<String> titles,
    List<String> texts,
  ) => SingleChildScrollView(
    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
    child: Column(
      children: [
        SizedBox(height: 24),
        SizedBox(
          height: _visualHeight(context),
          child: FittedBox(fit: BoxFit.scaleDown, child: _visual(i, scheme)),
        ),
        SizedBox(height: 32),
        Text(
          titles[i],
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        SizedBox(height: 12),
        Text(
          texts[i],
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
