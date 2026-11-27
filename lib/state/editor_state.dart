import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import '../models/qr_style.dart';
import '../qr/qr_matrix.dart';
import '../services/history_db.dart';
import '../services/logo_store.dart';
import '../services/settings_service.dart';

class EditorState extends ChangeNotifier {
  final SettingsService settings;

  String text = '';
  QrStyle style;
  String? logoPath;
  ui.Image? logoImage;
  QrMatrix? matrix;
  bool tooLong = false;

  EditorState(this.settings) : style = settings.defaultStyle;

  bool get canExport => matrix != null;

  void setText(String value) {
    if (value == text) return;
    text = value;
    _rebuild();
  }

  void setStyle(QrStyle value) {
    if (value == style) return;
    style = value;
    notifyListeners();
  }

  void resetStyle() {
    style = settings.defaultStyle;
    notifyListeners();
  }

  Future<void> setLogo(String path) async {
    final img = await LogoStore.loadUiImage(path);
    logoPath = path;
    logoImage = img;
    _rebuild();
  }

  void clearLogo() {
    logoPath = null;
    logoImage = null;
    _rebuild();
  }

  /// Loads a history entry into the editor; the logo is skipped if its file is missing.
  Future<void> loadEntry(HistoryEntry e) async {
    text = e.text;
    style = e.style;
    logoPath = null;
    logoImage = null;
    final path = e.logoPath;
    if (path != null && await File(path).exists()) {
      try {
        logoImage = await LogoStore.loadUiImage(path);
        logoPath = path;
      } catch (_) {
        logoImage = null;
        logoPath = null;
      }
    }
    _rebuild();
  }

  void _rebuild() {
    if (text.isEmpty) {
      matrix = null;
      tooLong = false;
    } else {
      try {
        matrix = QrMatrix.build(text, hasLogo: logoPath != null);
        tooLong = false;
      } on QrTooLongException {
        matrix = null;
        tooLong = true;
      }
    }
    notifyListeners();
  }
}
