import 'package:flutter/painting.dart';

import '../models/qr_style.dart';

class QrTemplate {
  final String name;
  final QrStyle style;

  const QrTemplate(this.name, this.style);
}

const List<QrTemplate> qrTemplates = [
  QrTemplate(
    'Klasik',
    QrStyle(
      pattern: DataPattern.square,
      eye: EyeStyle.square,
      fg: Color(0xFF000000),
      bg: Color(0xFFFFFFFF),
    ),
  ),
  QrTemplate(
    'Yumuşak',
    QrStyle(
      pattern: DataPattern.rounded,
      eye: EyeStyle.rounded,
      fg: Color(0xFF1A237E),
      bg: Color(0xFFFFFFFF),
    ),
  ),
  QrTemplate(
    'Nokta',
    QrStyle(
      pattern: DataPattern.dots,
      eye: EyeStyle.circle,
      fg: Color(0xFF004D40),
      bg: Color(0xFFFFFFFF),
    ),
  ),
  QrTemplate(
    'Akış',
    QrStyle(
      pattern: DataPattern.fluid,
      eye: EyeStyle.rounded,
      fg: Color(0xFF4A148C),
      bg: Color(0xFFFFF8E1),
    ),
  ),
];
