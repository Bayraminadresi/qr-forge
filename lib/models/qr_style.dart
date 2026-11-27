import 'dart:convert';

import 'package:flutter/painting.dart';

enum DataPattern { square, rounded, dots, fluid }

enum EyeStyle { square, rounded, circle }

class QrStyle {
  final DataPattern pattern;
  final EyeStyle eye;
  final Color fg;
  final Color bg;

  const QrStyle({
    required this.pattern,
    required this.eye,
    required this.fg,
    required this.bg,
  });

  static const QrStyle defaults = QrStyle(
    pattern: DataPattern.square,
    eye: EyeStyle.square,
    fg: Color(0xFF000000),
    bg: Color(0xFFFFFFFF),
  );

  QrStyle copyWith({DataPattern? pattern, EyeStyle? eye, Color? fg, Color? bg}) {
    return QrStyle(
      pattern: pattern ?? this.pattern,
      eye: eye ?? this.eye,
      fg: fg ?? this.fg,
      bg: bg ?? this.bg,
    );
  }

  Map<String, dynamic> toJson() => {
        'pattern': pattern.name,
        'eye': eye.name,
        'fg': fg.toARGB32(),
        'bg': bg.toARGB32(),
      };

  static QrStyle fromJson(Map<String, dynamic> json) {
    DataPattern pattern = defaults.pattern;
    for (final p in DataPattern.values) {
      if (p.name == json['pattern']) pattern = p;
    }
    EyeStyle eye = defaults.eye;
    for (final e in EyeStyle.values) {
      if (e.name == json['eye']) eye = e;
    }
    final fg = json['fg'] is int ? Color(json['fg'] as int) : defaults.fg;
    final bg = json['bg'] is int ? Color(json['bg'] as int) : defaults.bg;
    return QrStyle(pattern: pattern, eye: eye, fg: fg, bg: bg);
  }

  String toJsonString() => jsonEncode(toJson());

  static QrStyle fromJsonString(String s) {
    try {
      final decoded = jsonDecode(s);
      if (decoded is Map<String, dynamic>) return fromJson(decoded);
    } catch (_) {}
    return defaults;
  }

  @override
  bool operator ==(Object other) =>
      other is QrStyle &&
      other.pattern == pattern &&
      other.eye == eye &&
      other.fg.toARGB32() == fg.toARGB32() &&
      other.bg.toARGB32() == bg.toARGB32();

  @override
  int get hashCode => Object.hash(pattern, eye, fg.toARGB32(), bg.toARGB32());
}
