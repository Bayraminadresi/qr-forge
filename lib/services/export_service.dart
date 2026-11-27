import 'dart:io';
import 'dart:typed_data';

import 'package:gal/gal.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExportService {
  static Future<bool> saveToGallery(Uint8List png) async {
    try {
      await Gal.putImageBytes(
        png,
        album: 'QR Atölye',
        name: 'qr_${DateTime.now().millisecondsSinceEpoch}',
      );
      return true;
    } on GalException {
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> sharePng(Uint8List png) async {
    final dir = await getTemporaryDirectory();
    final file = File(
      p.join(dir.path, 'qr_${DateTime.now().millisecondsSinceEpoch}.png'),
    );
    await file.writeAsBytes(png);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: 'image/png')]),
    );
  }
}
