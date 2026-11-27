import 'package:flutter_test/flutter_test.dart';
import 'package:qr_atolye/qr/templates.dart';
import 'package:qr_atolye/qr/wifi_payload.dart';
import 'package:qr_atolye/services/settings_service.dart';
import 'package:qr_atolye/strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() => S.lang = AppLang.en);

  test('English is the default and Turkish switches the UI strings', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsService();
    await settings.load();
    expect(S.lang, AppLang.en);
    expect(S.tabCreate, 'Create');
    expect(qrTemplates.first.name, 'Classic');
    expect(WifiSecurity.none.label, 'Open');

    await settings.setLanguage(AppLang.tr);
    expect(S.tabCreate, 'Oluştur');
    expect(qrTemplates.first.name, 'Klasik');
    expect(WifiSecurity.none.label, 'Şifresiz');
    expect(S.captionSuggestions.first, 'Beni tara');
  });

  test('saved language is restored on load', () async {
    SharedPreferences.setMockInitialValues({'language': 'tr'});
    await SettingsService().load();
    expect(S.lang, AppLang.tr);
  });

  test('app name is the English brand in both languages', () {
    for (final l in AppLang.values) {
      S.lang = l;
      expect(S.appName, 'QR Forge');
    }
  });
}
