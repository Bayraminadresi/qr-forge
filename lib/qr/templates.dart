import 'package:flutter/painting.dart';

import '../models/qr_style.dart';
import '../strings.dart';

class QrTemplate {
  /// Stable id; the shown name comes from [S.templateName].
  final String id;
  final QrStyle style;

  const QrTemplate(this.id, this.style);

  String get name => S.templateName(id);
}

const List<QrTemplate> qrTemplates = [
  QrTemplate(
    'classic',
    QrStyle(
      pattern: DataPattern.square,
      eye: EyeStyle.square,
      fg: Color(0xFF000000),
      bg: Color(0xFFFFFFFF),
    ),
  ),
  QrTemplate(
    'soft',
    QrStyle(
      pattern: DataPattern.rounded,
      eye: EyeStyle.rounded,
      fg: Color(0xFF1A237E),
      bg: Color(0xFFFFFFFF),
    ),
  ),
  QrTemplate(
    'dots',
    QrStyle(
      pattern: DataPattern.dots,
      eye: EyeStyle.circle,
      fg: Color(0xFF004D40),
      bg: Color(0xFFFFFFFF),
    ),
  ),
  QrTemplate(
    'flow',
    QrStyle(
      pattern: DataPattern.fluid,
      eye: EyeStyle.rounded,
      fg: Color(0xFF4A148C),
      bg: Color(0xFFFFF8E1),
    ),
  ),
];
