import 'package:flutter_test/flutter_test.dart';
import 'package:qr_atolye/qr/qr_matrix.dart';

void main() {
  test('short link builds a matrix', () {
    final m = QrMatrix.build('https://example.com', hasLogo: false);
    expect(m.size, greaterThan(0));
    // Top-left corner of the finder pattern must be dark.
    expect(m.isDark(0, 0), isTrue);
  });

  test('very long text at level H throws QrTooLongException', () {
    final text = 'a' * 3000;
    expect(
      () => QrMatrix.build(text, hasLogo: true),
      throwsA(isA<QrTooLongException>()),
    );
  });

  test('level H size is greater than or equal to level M', () {
    const text = 'https://example.com/a/somewhat/longer/path?x=1&y=2';
    final m = QrMatrix.build(text, hasLogo: false);
    final h = QrMatrix.build(text, hasLogo: true);
    expect(h.size, greaterThanOrEqualTo(m.size));
  });

  test('text with non-ASCII (Turkish) characters', () {
    final m = QrMatrix.build('Merhaba dünya, çğıöşü', hasLogo: false);
    expect(m.size, greaterThan(0));
  });
}
