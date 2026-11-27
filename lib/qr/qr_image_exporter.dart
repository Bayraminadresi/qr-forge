import 'dart:typed_data';
import 'dart:ui' as ui;

import '../models/qr_style.dart';
import 'qr_art_painter.dart';
import 'qr_matrix.dart';

Future<Uint8List> renderQrPng({
  required QrMatrix matrix,
  required QrStyle style,
  ui.Image? logo,
  required int sizePx,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final size = ui.Size(sizePx.toDouble(), sizePx.toDouble());
  QrArtPainter(matrix: matrix, style: style, logo: logo).paint(canvas, size);
  final picture = recorder.endRecording();
  final image = await picture.toImage(sizePx, sizePx);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  picture.dispose();
  image.dispose();
  return data!.buffer.asUint8List();
}
