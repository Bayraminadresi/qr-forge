import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:qr_atolye/models/qr_style.dart';
import 'package:qr_atolye/qr/qr_art_painter.dart';
import 'package:qr_atolye/qr/qr_matrix.dart';

/// The center pixel of every data module (outside the eyes) must match the matrix.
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
        // Eye center (3,3) must be dark in every style.
        final lr = r < 7 ? r : r - (n - 7);
        final lc = c < 7 ? c : c - (n - 7);
        if (lr == 3 && lc == 3 && !darkAt(x, y)) bad++;
        if ((lr == 1 || lr == 5) && lc == 3 && darkAt(x, y)) bad++; // hole
        continue;
      }
      if (darkAt(x, y) != m.isDark(r, c)) bad++;
    }
  }
  // Quiet zone must be light.
  if (darkAt(px, px)) bad++;
  img.dispose();
  return bad;
}

void main() {
  final m = QrMatrix.build('https://example.com', hasLogo: false);
  for (final p in DataPattern.values) {
    for (final e in EyeStyle.values) {
      test('pattern ${p.name} + eye ${e.name}: module centers are correct', () async {
        final style = QrStyle.defaults.copyWith(pattern: p, eye: e);
        expect(await _mismatches(m, style), 0);
      });
    }
  }
}
