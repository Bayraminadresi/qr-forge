import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_atolye/models/qr_style.dart';
import 'package:qr_atolye/qr/palette.dart';
import 'package:qr_atolye/qr/templates.dart';

void main() {
  test('her şablon JSON gidiş-dönüşte eşit kalır', () {
    expect(qrTemplates.length, 4);
    for (final t in qrTemplates) {
      final back = QrStyle.fromJsonString(t.style.toJsonString());
      expect(back, t.style, reason: t.name);
    }
  });

  test('defaults JSON biçimi', () {
    final json = QrStyle.defaults.toJson();
    expect(json['pattern'], 'square');
    expect(json['eye'], 'square');
    expect(json['fg'], 0xFF000000);
    expect(json['bg'], 0xFFFFFFFF);
  });

  test('bilinmeyen enum adı varsayılana döner', () {
    final s = QrStyle.fromJsonString(
        '{"pattern":"zigzag","eye":"star","fg":4278190080,"bg":4294967295}');
    expect(s.pattern, DataPattern.square);
    expect(s.eye, EyeStyle.square);
  });

  test('bozuk JSON varsayılan döner', () {
    expect(QrStyle.fromJsonString('xx'), QrStyle.defaults);
  });

  test('copyWith ve palet', () {
    final s = QrStyle.defaults.copyWith(fg: const Color(0xFF1A237E));
    expect(s.fg.toARGB32(), 0xFF1A237E);
    expect(s.bg, QrStyle.defaults.bg);
    expect(qrPalette.length, 16);
  });
}
