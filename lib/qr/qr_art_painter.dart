import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../models/qr_style.dart';
import 'qr_matrix.dart';

/// Shared by the live preview, style cards, history thumbnails and PNG export.
class QrArtPainter extends CustomPainter {
  final QrMatrix matrix;
  final QrStyle style;
  final ui.Image? logo;

  QrArtPainter({required this.matrix, required this.style, this.logo});

  bool _isEye(int r, int c) {
    final n = matrix.size;
    return (r < 7 && c < 7) || (r < 7 && c >= n - 7) || (r >= n - 7 && c < 7);
  }

  /// Neighbor check for the fluid pattern: outside the matrix and finder areas count as light.
  bool _darkData(int r, int c) {
    final n = matrix.size;
    if (r < 0 || c < 0 || r >= n || c >= n) return false;
    if (_isEye(r, c)) return false;
    return matrix.isDark(r, c);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final n = matrix.size;
    final total = n + 8;
    final m = size.width / total;
    final origin = 4 * m;

    canvas.drawRect(Offset.zero & size, Paint()..color = style.bg);

    final fgPaint = Paint()
      ..color = style.fg
      ..isAntiAlias = true;

    // Data modules
    final data = Path();
    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        if (_isEye(r, c) || !matrix.isDark(r, c)) continue;
        final x = origin + c * m;
        final y = origin + r * m;
        final rect = Rect.fromLTWH(x, y, m, m);
        switch (style.pattern) {
          case DataPattern.square:
            data.addRect(rect);
            break;
          case DataPattern.rounded:
            data.addRRect(RRect.fromRectAndRadius(rect, Radius.circular(0.3 * m)));
            break;
          case DataPattern.dots:
            data.addOval(Rect.fromCircle(center: rect.center, radius: 0.42 * m));
            break;
          case DataPattern.fluid:
            final up = _darkData(r - 1, c);
            final down = _darkData(r + 1, c);
            final left = _darkData(r, c - 1);
            final right = _darkData(r, c + 1);
            final round = Radius.circular(0.5 * m);
            data.addRRect(RRect.fromRectAndCorners(
              rect,
              topLeft: (!up && !left) ? round : Radius.zero,
              topRight: (!up && !right) ? round : Radius.zero,
              bottomLeft: (!down && !left) ? round : Radius.zero,
              bottomRight: (!down && !right) ? round : Radius.zero,
            ));
            break;
        }
      }
    }
    canvas.drawPath(data, fgPaint);

    // Finder patterns (eyes)
    _drawEye(canvas, origin, origin, m, fgPaint);
    _drawEye(canvas, origin + (n - 7) * m, origin, m, fgPaint);
    _drawEye(canvas, origin, origin + (n - 7) * m, m, fgPaint);

    // Caption frame ("Beni tara") below the QR.
    if (style.hasCaption) _drawCaption(canvas, size.width, m);

    // Logo
    final img = logo;
    if (img != null) {
      final box = 0.2 * n * m;
      final center = Offset(size.width / 2, size.width / 2);
      final boxRect = Rect.fromCenter(center: center, width: box, height: box);
      canvas.drawRRect(
        RRect.fromRectAndRadius(boxRect.inflate(m), Radius.circular(m)),
        Paint()..color = style.bg,
      );
      final iw = img.width.toDouble();
      final ih = img.height.toDouble();
      final scale = math.min(box / iw, box / ih);
      final dst = Rect.fromCenter(center: center, width: iw * scale, height: ih * scale);
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, iw, ih),
        dst,
        Paint()..filterQuality = FilterQuality.medium,
      );
    }
  }

  /// Pill-shaped label in [style.fg] with the caption in [style.bg].
  /// The QR keeps a quiet zone of 3.5 modules above the pill.
  void _drawCaption(Canvas canvas, double w, double m) {
    final pill = captionRect(w, m);
    canvas.drawRRect(
      RRect.fromRectAndRadius(pill, Radius.circular(pill.height * 0.35)),
      Paint()
        ..color = style.fg
        ..isAntiAlias = true,
    );
    final maxTextWidth = pill.width - pill.height * 0.8;
    var fontSize = pill.height * 0.5;
    TextPainter layout() => TextPainter(
          text: TextSpan(
            text: style.caption.trim(),
            style: TextStyle(
              color: style.bg,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: fontSize * 0.04,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout();
    var tp = layout();
    if (tp.width > maxTextWidth) {
      fontSize *= maxTextWidth / tp.width;
      tp = layout();
    }
    tp.paint(
      canvas,
      Offset(pill.center.dx - tp.width / 2, pill.center.dy - tp.height / 2),
    );
  }

  /// Caption pill geometry for an image of width [w] and module size [m].
  static Rect captionRect(double w, double m) => Rect.fromLTRB(
        4 * m,
        w - 0.5 * m,
        w - 4 * m,
        w * (1 + QrStyle.captionBandRatio) - 3 * m,
      );

  void _drawEye(Canvas canvas, double x, double y, double m, Paint paint) {
    final outer = Rect.fromLTWH(x, y, 7 * m, 7 * m);
    final hole = Rect.fromLTWH(x + m, y + m, 5 * m, 5 * m);
    final inner = Rect.fromLTWH(x + 2 * m, y + 2 * m, 3 * m, 3 * m);
    final ring = Path()..fillType = PathFillType.evenOdd;
    final center = Path();
    switch (style.eye) {
      case EyeStyle.square:
        ring.addRect(outer);
        ring.addRect(hole);
        center.addRect(inner);
        break;
      case EyeStyle.rounded:
        ring.addRRect(RRect.fromRectAndRadius(outer, Radius.circular(2 * m)));
        ring.addRRect(RRect.fromRectAndRadius(hole, Radius.circular(1.5 * m)));
        center.addRRect(RRect.fromRectAndRadius(inner, Radius.circular(m)));
        break;
      case EyeStyle.circle:
        ring.addOval(outer);
        ring.addOval(hole);
        center.addOval(inner);
        break;
    }
    canvas.drawPath(ring, paint);
    canvas.drawPath(center, paint);
  }

  @override
  bool shouldRepaint(covariant QrArtPainter old) =>
      !identical(old.matrix, matrix) || old.style != style || !identical(old.logo, logo);
}
