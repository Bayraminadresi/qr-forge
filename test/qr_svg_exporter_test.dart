import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:qr_atolye/models/export_format.dart';
import 'package:qr_atolye/models/qr_style.dart';
import 'package:qr_atolye/qr/qr_matrix.dart';
import 'package:qr_atolye/qr/qr_svg_exporter.dart';

void main() {
  final m = QrMatrix.build('https://example.com', hasLogo: false);
  final total = m.size + 8;

  for (final p in DataPattern.values) {
    for (final e in EyeStyle.values) {
      test('svg for pattern ${p.name} + eye ${e.name} is well-formed', () {
        final svg = buildQrSvg(
          matrix: m,
          style: QrStyle.defaults.copyWith(pattern: p, eye: e),
          sizePx: 1024,
        );
        expect(svg, startsWith('<?xml'));
        expect(svg, contains('viewBox="0 0 $total $total"'));
        expect(svg, contains('width="1024"'));
        expect(svg, contains('fill="#000000"'));
        expect(svg, contains('fill="#FFFFFF"'));
        expect(svg, contains('fill-rule="evenodd"'));
        expect(svg.trim(), endsWith('</svg>'));
        expect(svg, isNot(contains('NaN')));
      });
    }
  }

  test('svg embeds the logo as a data URI', () {
    final svg = buildQrSvg(
      matrix: QrMatrix.build('https://example.com', hasLogo: true),
      style: QrStyle.defaults,
      logoBytes: Uint8List.fromList([1, 2, 3]),
      logoMime: 'image/png',
      sizePx: 512,
    );
    expect(svg, contains('href="data:image/png;base64,AQID"'));
  });

  test('export format names round-trip', () {
    for (final f in ExportFormat.values) {
      expect(ExportFormat.fromName(f.name), f);
    }
    expect(ExportFormat.fromName('bmp'), ExportFormat.png);
    expect(ExportFormat.svg.isRaster, isFalse);
  });
}
