import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_atolye/qr/contrast.dart';

void main() {
  const black = Color(0xFF000000);
  const white = Color(0xFFFFFFFF);

  test('siyah/beyaz oranı 21, uyarı yok', () {
    expect(contrastRatio(black, white), closeTo(21, 0.01));
    expect(contrastWarnings(black, white), isEmpty);
  });

  test('açık gri ön plan + beyaz arka plan → low', () {
    final w = contrastWarnings(const Color(0xFFDDDDDD), white);
    expect(w, contains(ContrastWarning.low));
  });

  test('beyaz ön plan + siyah arka plan → inverted', () {
    final w = contrastWarnings(white, black);
    expect(w, [ContrastWarning.inverted]);
  });
}
