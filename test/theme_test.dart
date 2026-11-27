import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_forge/qr/contrast.dart';
import 'package:qr_forge/services/settings_service.dart';
import 'package:qr_forge/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('theme defaults to system and the choice is saved', () async {
    SharedPreferences.setMockInitialValues({});
    final s = SettingsService();
    await s.load();
    expect(s.themeMode.value, ThemeMode.system);

    await s.setThemeMode(ThemeMode.dark);
    final reloaded = SettingsService();
    await reloaded.load();
    expect(reloaded.themeMode.value, ThemeMode.dark);
  });

  test('dark theme text is clearly brighter than the Material default', () {
    final def = ColorScheme.fromSeed(seedColor: Colors.indigo, brightness: Brightness.dark);
    final ours = AppTheme.dark().colorScheme;
    final defMain = contrastRatio(def.onSurface, def.surface);
    final defSecondary = contrastRatio(def.onSurfaceVariant, def.surface);
    final main = contrastRatio(ours.onSurface, ours.surface);
    final secondary = contrastRatio(ours.onSurfaceVariant, ours.surface);
    // ignore: avoid_print
    print('main text ${defMain.toStringAsFixed(1)} -> ${main.toStringAsFixed(1)}, '
        'secondary text ${defSecondary.toStringAsFixed(1)} -> ${secondary.toStringAsFixed(1)}');
    expect(main, greaterThanOrEqualTo(17));
    expect(secondary, greaterThanOrEqualTo(14));
    expect(secondary, greaterThan(defSecondary));
    expect(contrastRatio(ours.primary, ours.surface), greaterThanOrEqualTo(10));
  });
}
