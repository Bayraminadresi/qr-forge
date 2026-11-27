import 'package:material_ui/material_ui.dart';

/// App themes. The dark theme raises text contrast above the Material
/// defaults, which read as faint on many phone screens.
class AppTheme {
  static const Color _seed = Colors.indigo;

  static ThemeData light() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
      );

  static ThemeData dark() {
    final base = ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark);
    final scheme = base.copyWith(
      surface: const Color(0xFF101116),
      onSurface: const Color(0xFFF4F3F8),
      // Secondary text (subtitles, hints, info lines): close to white instead of mid grey.
      onSurfaceVariant: const Color(0xFFE2E1EB),
      outline: const Color(0xFFB4B2C0),
      outlineVariant: const Color(0xFF5E5C6A),
      primary: const Color(0xFFC3CAFF),
      onPrimaryContainer: const Color(0xFFF0F1FF),
      onSecondaryContainer: const Color(0xFFF0F0FA),
      onTertiaryContainer: const Color(0xFFFFF0F6),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
    );
  }
}
