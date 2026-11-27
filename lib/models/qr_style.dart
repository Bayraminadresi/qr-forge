import 'dart:convert';

import 'package:flutter/painting.dart';

enum DataPattern { square, rounded, dots, fluid }

enum EyeStyle { square, rounded, circle }

class QrStyle {
  final DataPattern pattern;
  final EyeStyle eye;
  final Color fg;
  final Color bg;

  /// Text shown in a frame below the QR ("Beni tara"); empty = no frame.
  final String caption;

  /// Extra image height (relative to width) used by the caption band.
  static const double captionBandRatio = 0.2;
  static const int captionMaxLength = 30;

  const QrStyle({
    required this.pattern,
    required this.eye,
    required this.fg,
    required this.bg,
    this.caption = '',
  });

  static const QrStyle defaults = QrStyle(
    pattern: DataPattern.square,
    eye: EyeStyle.square,
    fg: Color(0xFF000000),
    bg: Color(0xFFFFFFFF),
  );

  bool get hasCaption => caption.trim().isNotEmpty;

  /// Height / width of the exported image.
  double get aspectHeight => hasCaption ? 1 + captionBandRatio : 1;

  QrStyle copyWith({
    DataPattern? pattern,
    EyeStyle? eye,
    Color? fg,
    Color? bg,
    String? caption,
  }) {
    return QrStyle(
      pattern: pattern ?? this.pattern,
      eye: eye ?? this.eye,
      fg: fg ?? this.fg,
      bg: bg ?? this.bg,
      caption: caption ?? this.caption,
    );
  }

  /// `caption` is only written when set, so older entries keep identical JSON.
  Map<String, dynamic> toJson() => {
        'pattern': pattern.name,
        'eye': eye.name,
        'fg': fg.toARGB32(),
        'bg': bg.toARGB32(),
        if (caption.isNotEmpty) 'caption': caption,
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
    final caption = json['caption'] is String ? json['caption'] as String : '';
    return QrStyle(pattern: pattern, eye: eye, fg: fg, bg: bg, caption: caption);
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
      other.bg.toARGB32() == bg.toARGB32() &&
      other.caption == caption;

  @override
  int get hashCode =>
      Object.hash(pattern, eye, fg.toARGB32(), bg.toARGB32(), caption);
}
