import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../models/qr_style.dart';
import '../qr/qr_art_painter.dart';
import '../qr/qr_matrix.dart';
import '../strings.dart';

class QrPreview extends StatelessWidget {
  final QrMatrix? matrix;
  final QrStyle style;
  final ui.Image? logo;
  final double size;

  const QrPreview({
    super.key,
    required this.matrix,
    required this.style,
    this.logo,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final mtx = matrix;
    if (mtx == null) {
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.outline),
          borderRadius: BorderRadius.circular(8),
        ),
        child: size >= 120
            ? Text(
                S.previewEmpty,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
              )
            : null,
      );
    }
    return SizedBox(
      width: size,
      height: size * style.aspectHeight,
      child: CustomPaint(
        painter: QrArtPainter(matrix: mtx, style: style, logo: logo),
      ),
    );
  }
}
