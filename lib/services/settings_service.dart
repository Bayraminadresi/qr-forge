import 'package:material_ui/material_ui.dart' show ThemeMode, ValueNotifier;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/export_format.dart';
import '../strings.dart';

class SettingsService {
  static const _kExportSize = 'export_size';
  static const _kHistoryEnabled = 'history_enabled';
  static const _kExportFormat = 'export_format';
  static const _kOnboardingDone = 'onboarding_done';
  static const _kLanguage = 'language';
  static const _kThemeMode = 'theme_mode';
  // No longer used: the "default style" setting was removed.
  static const _kLegacyDefaultStyle = 'default_style';
  static const List<int> exportSizes = [512, 1024, 2048];

  SharedPreferences? _prefs;
  int _exportSize = 1024;
  bool _historyEnabled = true;
  ExportFormat _exportFormat = ExportFormat.png;
  bool _onboardingDone = false;

  /// App theme (system / light / dark); the app rebuilds when it changes.
  final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.system);

  ExportFormat get exportFormat => _exportFormat;
  int get exportSize => _exportSize;
  bool get historyEnabled => _historyEnabled;
  bool get onboardingDone => _onboardingDone;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    final size = prefs.getInt(_kExportSize) ?? 1024;
    _exportSize = exportSizes.contains(size) ? size : 1024;
    _historyEnabled = prefs.getBool(_kHistoryEnabled) ?? true;
    _exportFormat = ExportFormat.fromName(prefs.getString(_kExportFormat));
    _onboardingDone = prefs.getBool(_kOnboardingDone) ?? false;
    themeMode.value = ThemeMode.values.firstWhere(
      (m) => m.name == prefs.getString(_kThemeMode),
      orElse: () => ThemeMode.system,
    );
    S.lang = prefs.getString(_kLanguage) == AppLang.tr.name
        ? AppLang.tr
        : AppLang.en;
    if (prefs.containsKey(_kLegacyDefaultStyle)) {
      await prefs.remove(_kLegacyDefaultStyle);
    }
  }

  Future<void> setExportFormat(ExportFormat format) async {
    _exportFormat = format;
    await _prefs?.setString(_kExportFormat, format.name);
  }

  Future<void> setExportSize(int size) async {
    _exportSize = size;
    await _prefs?.setInt(_kExportSize, size);
  }

  Future<void> setHistoryEnabled(bool value) async {
    _historyEnabled = value;
    await _prefs?.setBool(_kHistoryEnabled, value);
  }

  AppLang get language => S.lang;

  /// Also switches [S.lang] so new builds use the chosen language.
  Future<void> setLanguage(AppLang value) async {
    S.lang = value;
    await _prefs?.setString(_kLanguage, value.name);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    await _prefs?.setString(_kThemeMode, mode.name);
  }

  Future<void> setOnboardingDone(bool value) async {
    _onboardingDone = value;
    await _prefs?.setBool(_kOnboardingDone, value);
  }
}
