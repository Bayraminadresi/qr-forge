import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:qr_atolye/models/qr_style.dart';
import 'package:qr_atolye/qr/qr_art_painter.dart';
import 'package:qr_atolye/qr/qr_image_exporter.dart';
import 'package:qr_atolye/qr/qr_matrix.dart';
import 'package:qr_atolye/qr/qr_svg_exporter.dart';

void main() {
  final m = QrMatrix.build('https://example.com', hasLogo: false);

  test('caption survives JSON; no caption keeps the old JSON shape', () {
    final s = QrStyle.defaults.copyWith(caption: 'Beni tara');
    expect(QrStyle.fromJsonString(s.toJsonString()), s);
    expect(QrStyle.defaults.toJsonString().contains('caption'), isFalse);
  });

  test('export is taller only when a caption is set', () {
    expect(exportHeight(QrStyle.defaults, 1000), 1000);
    expect(exportHeight(QrStyle.defaults.copyWith(caption: 'x'), 1000), 1200);
    expect(exportHeight(QrStyle.defaults.copyWith(caption: '   '), 1000), 1000);
  });

  test('caption pill keeps a quiet zone below the QR', () {
    const w = 330.0;
    final mod = w / (m.size + 8);
    final pill = QrArtPainter.captionRect(w, mod);
    final qrBottom = 4 * mod + m.size * mod;
    expect(pill.top - qrBottom, closeTo(3.5 * mod, 1e-9));
    expect(pill.bottom, lessThan(w * 1.2));
  });

  test('QR area is unchanged by the caption (center pixels match)', () async {
    const px = 10;
    final side = (m.size + 8) * px;
    Future<ui.Image> render(QrStyle s) async {
      final rec = ui.PictureRecorder();
      final h = (side * s.aspectHeight).round();
      QrArtPainter(matrix: m, style: s)
          .paint(ui.Canvas(rec), ui.Size(side.toDouble(), h.toDouble()));
      return rec.endRecording().toImage(side, h);
    }

    final a = await render(QrStyle.defaults);
    final b = await render(QrStyle.defaults.copyWith(caption: 'Beni tara'));
    final da = (await a.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    final db = (await b.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    var diff = 0;
    // The pill may use the last half module of the bottom quiet zone.
    for (var y = 0; y < side - px; y++) {
      for (var x = 0; x < side; x++) {
        final i = (y * side + x) * 4;
        if (da.getUint8(i) != db.getUint8(i)) diff++;
      }
    }
    expect(b.height, (side * 1.2).round());
    expect(diff, 0);
  });

  test('svg includes the escaped caption and taller viewBox', () {
    final svg = buildQrSvg(
      matrix: m,
      style: QrStyle.defaults.copyWith(caption: 'Tara & <gel>'),
      sizePx: 1000,
    );
    expect(svg, contains('height="1200"'));
    expect(svg, contains('Tara &amp; &lt;gel&gt;</text>'));
  });
}
