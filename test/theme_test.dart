import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:qr_forge/services/settings_service.dart';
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
}
