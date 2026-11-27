import 'package:shared_preferences/shared_preferences.dart';

import '../models/export_format.dart';

class SettingsService {
  static const _kExportSize = 'export_size';
  static const _kHistoryEnabled = 'history_enabled';
  static const _kExportFormat = 'export_format';
  static const _kOnboardingDone = 'onboarding_done';
  // No longer used: the "default style" setting was removed.
  static const _kLegacyDefaultStyle = 'default_style';
  static const List<int> exportSizes = [512, 1024, 2048];

  SharedPreferences? _prefs;
  int _exportSize = 1024;
  bool _historyEnabled = true;
  ExportFormat _exportFormat = ExportFormat.png;
  bool _onboardingDone = false;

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

  Future<void> setOnboardingDone(bool value) async {
    _onboardingDone = value;
    await _prefs?.setBool(_kOnboardingDone, value);
  }
}
