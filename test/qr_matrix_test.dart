import 'package:flutter_test/flutter_test.dart';
import 'package:qr_atolye/qr/qr_matrix.dart';

void main() {
  test('kısa link matris üretir', () {
    final m = QrMatrix.build('https://example.com', hasLogo: false);
    expect(m.size, greaterThan(0));
    // Sol üst bulucu deseninin köşesi koyu olmalı.
    expect(m.isDark(0, 0), isTrue);
  });

  test('çok uzun metin H seviyesinde QrTooLongException', () {
    final text = 'a' * 3000;
    expect(
      () => QrMatrix.build(text, hasLogo: true),
      throwsA(isA<QrTooLongException>()),
    );
  });

  test('H seviyesi M seviyesinden büyük ya da eşit', () {
    const text = 'https://example.com/biraz/daha/uzun/bir/yol?x=1&y=2';
    final m = QrMatrix.build(text, hasLogo: false);
    final h = QrMatrix.build(text, hasLogo: true);
    expect(h.size, greaterThanOrEqualTo(m.size));
  });

  test('Türkçe karakterli metin', () {
    final m = QrMatrix.build('Merhaba dünya, çğıöşü', hasLogo: false);
    expect(m.size, greaterThan(0));
  });
}
