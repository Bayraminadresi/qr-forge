import 'dart:typed_data';
import 'dart:ui' as ui;

import '../models/qr_style.dart';
import 'qr_art_painter.dart';
import 'qr_matrix.dart';

/// Pixel height of an export that is [sizePx] wide (taller when a caption is set).
int exportHeight(QrStyle style, int sizePx) =>
    (sizePx * style.aspectHeight).round();

Future<Uint8List> renderQrPng({
  required QrMatrix matrix,
  required QrStyle style,
  ui.Image? logo,
  required int sizePx,
}) async {
  final height = exportHeight(style, sizePx);
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final size = ui.Size(sizePx.toDouble(), height.toDouble());
  QrArtPainter(matrix: matrix, style: style, logo: logo).paint(canvas, size);
  final picture = recorder.endRecording();
  final image = await picture.toImage(sizePx, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  picture.dispose();
  image.dispose();
  return data!.buffer.asUint8List();
}
