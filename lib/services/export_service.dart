import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/export_format.dart';
import '../models/qr_style.dart';
import '../qr/qr_image_exporter.dart';
import '../qr/qr_matrix.dart';
import '../qr/qr_svg_exporter.dart';
import '../strings.dart';

class ExportFile {
  final Uint8List bytes;
  final ExportFormat format;

  ExportFile(this.bytes, this.format);

  String get fileName =>
      'qr_${DateTime.now().millisecondsSinceEpoch}.${format.ext}';
}

enum SaveResult { savedToGallery, savedToFile, cancelled, failed }

class ExportService {
  static const MethodChannel _files = MethodChannel('qr_atolye/files');

  static String? _mimeForPath(String path) {
    switch (p.extension(path).toLowerCase()) {
      case '.png':
        return 'image/png';
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.webp':
        return 'image/webp';
      case '.gif':
        return 'image/gif';
    }
    return null;
  }

  /// Renders the QR in the chosen format.
  static Future<ExportFile> build({
    required QrMatrix matrix,
    required QrStyle style,
    ui.Image? logoImage,
    String? logoPath,
    required ExportFormat format,
    required int sizePx,
  }) async {
    switch (format) {
      case ExportFormat.png:
        return ExportFile(
          await renderQrPng(matrix: matrix, style: style, logo: logoImage, sizePx: sizePx),
          format,
        );
      case ExportFormat.jpg:
        final png = await renderQrPng(
            matrix: matrix, style: style, logo: logoImage, sizePx: sizePx);
        final jpg = await _files.invokeMethod<Uint8List>(
          'pngToJpg',
          {'bytes': png, 'quality': 95},
        );
        return ExportFile(jpg!, format);
      case ExportFormat.svg:
        Uint8List? logoBytes;
        String? logoMime;
        if (logoImage != null && logoPath != null && await File(logoPath).exists()) {
          logoMime = _mimeForPath(logoPath);
          if (logoMime != null) logoBytes = await File(logoPath).readAsBytes();
        }
        final svg = buildQrSvg(
          matrix: matrix,
          style: style,
          logoBytes: logoBytes,
          logoMime: logoMime,
          sizePx: sizePx,
        );
        return ExportFile(Uint8List.fromList(utf8.encode(svg)), format);
    }
  }

  /// PNG/JPG go to the gallery album; SVG opens the system "save as" dialog.
  static Future<SaveResult> save(ExportFile file) async {
    if (file.format.isRaster) {
      try {
        await Gal.putImageBytes(
          file.bytes,
          album: S.galleryAlbum,
          name: 'qr_${DateTime.now().millisecondsSinceEpoch}',
        );
        return SaveResult.savedToGallery;
      } catch (_) {
        return SaveResult.failed;
      }
    }
    try {
      final r = await _files.invokeMethod<String>('saveDocument', {
        'bytes': file.bytes,
        'name': file.fileName,
        'mime': file.format.mime,
      });
      if (r == 'saved') return SaveResult.savedToFile;
      if (r == 'cancelled') return SaveResult.cancelled;
      return SaveResult.failed;
    } catch (_) {
      return SaveResult.failed;
    }
  }

  static Future<void> share(ExportFile file) async {
    final dir = await getTemporaryDirectory();
    final f = File(p.join(dir.path, file.fileName));
    await f.writeAsBytes(file.bytes);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(f.path, mimeType: file.format.mime)]),
    );
  }
}
