import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:qr_atolye/models/qr_style.dart';
import 'package:qr_atolye/qr/qr_art_painter.dart';
import 'package:qr_atolye/qr/qr_matrix.dart';

/// Her modülün merkez pikseli matristeki değerle eşleşmeli (göz dışı veri modülleri).
Future<int> _mismatches(QrMatrix m, QrStyle style) async {
  const px = 10;
  final n = m.size;
  final side = (n + 8) * px;
  final recorder = ui.PictureRecorder();
  QrArtPainter(matrix: m, style: style)
      .paint(ui.Canvas(recorder), ui.Size(side.toDouble(), side.toDouble()));
  final img = await recorder.endRecording().toImage(side, side);
  final bytes = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  bool darkAt(int x, int y) => bytes.getUint8((y * side + x) * 4) < 128;
  bool isEye(int r, int c) =>
      (r < 7 && c < 7) || (r < 7 && c >= n - 7) || (r >= n - 7 && c < 7);
  var bad = 0;
  for (var r = 0; r < n; r++) {
    for (var c = 0; c < n; c++) {
      final x = (4 + c) * px + px ~/ 2;
      final y = (4 + r) * px + px ~/ 2;
      if (isEye(r, c)) {
        // Göz merkezi (3,3) her stilde koyu olmalı.
        final lr = r < 7 ? r : r - (n - 7);
        final lc = c < 7 ? c : c - (n - 7);
        if (lr == 3 && lc == 3 && !darkAt(x, y)) bad++;
        if ((lr == 1 || lr == 5) && lc == 3 && darkAt(x, y)) bad++; // delik
        continue;
      }
      if (darkAt(x, y) != m.isDark(r, c)) bad++;
    }
  }
  // Quiet zone açık olmalı.
  if (darkAt(px, px)) bad++;
  img.dispose();
  return bad;
}

void main() {
  final m = QrMatrix.build('https://example.com', hasLogo: false);
  for (final p in DataPattern.values) {
    for (final e in EyeStyle.values) {
      test('desen ${p.name} + göz ${e.name} modül merkezleri doğru', () async {
        final style = QrStyle.defaults.copyWith(pattern: p, eye: e);
        expect(await _mismatches(m, style), 0);
      });
    }
  }
}
