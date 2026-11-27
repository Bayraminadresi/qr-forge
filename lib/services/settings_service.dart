import 'package:shared_preferences/shared_preferences.dart';

import '../models/export_format.dart';
import '../models/qr_style.dart';

class SettingsService {
  static const _kDefaultStyle = 'default_style';
  static const _kExportSize = 'export_size';
  static const _kHistoryEnabled = 'history_enabled';
  static const _kExportFormat = 'export_format';
  static const List<int> exportSizes = [512, 1024, 2048];

  SharedPreferences? _prefs;
  QrStyle _defaultStyle = QrStyle.defaults;
  int _exportSize = 1024;
  bool _historyEnabled = true;
  ExportFormat _exportFormat = ExportFormat.png;

  ExportFormat get exportFormat => _exportFormat;
  QrStyle get defaultStyle => _defaultStyle;
  int get exportSize => _exportSize;
  bool get historyEnabled => _historyEnabled;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    final styleJson = prefs.getString(_kDefaultStyle);
    _defaultStyle =
        styleJson == null ? QrStyle.defaults : QrStyle.fromJsonString(styleJson);
    final size = prefs.getInt(_kExportSize) ?? 1024;
    _exportSize = exportSizes.contains(size) ? size : 1024;
    _historyEnabled = prefs.getBool(_kHistoryEnabled) ?? true;
    _exportFormat = ExportFormat.fromName(prefs.getString(_kExportFormat));
  }

  Future<void> setExportFormat(ExportFormat format) async {
    _exportFormat = format;
    await _prefs?.setString(_kExportFormat, format.name);
  }

  Future<void> setDefaultStyle(QrStyle style) async {
    _defaultStyle = style;
    await _prefs?.setString(_kDefaultStyle, style.toJsonString());
  }

  Future<void> setExportSize(int size) async {
    _exportSize = size;
    await _prefs?.setInt(_kExportSize, size);
  }

  Future<void> setHistoryEnabled(bool value) async {
    _historyEnabled = value;
    await _prefs?.setBool(_kHistoryEnabled, value);
  }
}
