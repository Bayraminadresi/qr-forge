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

  test('resetStyle returns to the default from settings', () async {
    final custom = QrStyle.defaults.copyWith(pattern: DataPattern.dots);
    await settings.setDefaultStyle(custom);
    final e = EditorState(settings);
    expect(e.style, custom);
    e.setStyle(QrStyle.defaults.copyWith(pattern: DataPattern.fluid));
    e.resetStyle();
    expect(e.style, custom);
  });
}
