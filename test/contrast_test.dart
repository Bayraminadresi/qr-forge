import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_atolye/qr/contrast.dart';

void main() {
  const black = Color(0xFF000000);
  const white = Color(0xFFFFFFFF);

  test('black/white ratio is 21, no warnings', () {
    expect(contrastRatio(black, white), closeTo(21, 0.01));
    expect(contrastWarnings(black, white), isEmpty);
  });

  test('light gray foreground + white background -> low', () {
    final w = contrastWarnings(const Color(0xFFDDDDDD), white);
    expect(w, contains(ContrastWarning.low));
  });

  test('white foreground + black background -> inverted', () {
    final w = contrastWarnings(white, black);
    expect(w, [ContrastWarning.inverted]);
  });
}
