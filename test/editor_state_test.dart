import 'package:flutter_test/flutter_test.dart';
import 'package:qr_atolye/models/qr_style.dart';
import 'package:qr_atolye/services/settings_service.dart';
import 'package:qr_atolye/state/editor_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SettingsService settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = SettingsService();
    await settings.load();
  });

  test('setText builds a matrix, empty text clears it', () {
    final e = EditorState(settings);
    expect(e.matrix, isNull);
    e.setText('abc');
    expect(e.matrix, isNotNull);
    expect(e.canExport, isTrue);
    e.setText('');
    expect(e.matrix, isNull);
    expect(e.tooLong, isFalse);
  });

  test('very long text sets tooLong', () {
    final e = EditorState(settings);
    e.setText('a' * 3000);
    expect(e.matrix, isNull);
    expect(e.tooLong, isTrue);
  });

  test('resetStyle returns to the built-in default style', () {
    final e = EditorState(settings);
    expect(e.style, QrStyle.defaults);
    e.setStyle(QrStyle.defaults.copyWith(pattern: DataPattern.fluid, caption: 'x'));
    e.resetStyle();
    expect(e.style, QrStyle.defaults);
  });

  test('legacy default_style key is removed; onboarding starts not done', () async {
    SharedPreferences.setMockInitialValues({'default_style': '{"pattern":"dots"}'});
    final s = SettingsService();
    await s.load();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('default_style'), isFalse);
    expect(s.onboardingDone, isFalse);
    await s.setOnboardingDone(true);
    expect(prefs.getBool('onboarding_done'), isTrue);
  });
}
