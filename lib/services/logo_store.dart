import 'dart:io';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../state/editor_state.dart';
import 'history_db.dart';

class LogoStore {
  static Future<Directory> _logosDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'logos'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// Lets the user pick an image from the gallery and copies it into app storage; null if cancelled.
  static Future<String?> pickAndCopy() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
    );
    if (picked == null) return null;
    final dir = await _logosDir();
    var ext = p.extension(picked.name).replaceFirst('.', '').toLowerCase();
    if (ext.isEmpty) ext = 'png';
    final target = p.join(
      dir.path,
      'logo_${DateTime.now().millisecondsSinceEpoch}.$ext',
    );
    await File(target).writeAsBytes(await picked.readAsBytes());
    return target;
  }

  static Future<ui.Image> loadUiImage(String path) async {
    final bytes = await File(path).readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 512);
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  static Future<void> deleteIfUnused(
    String path,
    HistoryDb db,
    EditorState editor,
  ) async {
    if (editor.logoPath == path) return;
    if (await db.countByLogo(path) > 0) return;
    final f = File(path);
    if (await f.exists()) await f.delete();
  }

  /// Deletes files in logos/ that are referenced neither by the DB nor by the editor.
  static Future<void> cleanupOrphans(HistoryDb db, {String? keepPath}) async {
    final dir = await _logosDir();
    final used = await db.allLogoPaths();
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      if (used.contains(entity.path) || entity.path == keepPath) continue;
      try {
        await entity.delete();
      } catch (_) {}
    }
  }
}
