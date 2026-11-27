import 'package:qr/qr.dart';

class QrTooLongException implements Exception {}

class QrMatrix {
  final int size;
  final List<bool> _cells;

  QrMatrix._(this.size, this._cells);

  bool isDark(int row, int col) => _cells[row * size + col];

  /// Never called with empty text (the caller checks).
  static QrMatrix build(String text, {required bool hasLogo}) {
    try {
      final code = QrCode(
        payload: QrPayload.fromString(text),
        errorCorrectLevel:
            hasLogo ? QrErrorCorrectLevel.high : QrErrorCorrectLevel.medium,
      );
      final image = QrImage(code);
      final n = image.moduleCount;
      final cells = List<bool>.filled(n * n, false);
      for (var r = 0; r < n; r++) {
        for (var c = 0; c < n; c++) {
          cells[r * n + c] = image.isDark(r, c);
        }
      }
      return QrMatrix._(n, cells);
    } catch (_) {
      throw QrTooLongException();
    }
  }
}
