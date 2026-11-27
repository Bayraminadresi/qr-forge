import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../strings.dart';

/// Sharing the app itself: as a link, or as the installed APK (works offline).
class AppShare {
  static const MethodChannel _channel = MethodChannel('qr_atolye/files');

  static Future<void> shareLink() async {
    await SharePlus.instance.share(ShareParams(text: S.shareAppText));
  }

  static Future<void> shareApk() async {
    final source = await _channel.invokeMethod<String>('apkPath');
    if (source == null) throw StateError('APK path not available');
    final dir = await getTemporaryDirectory();
    final target = File(p.join(dir.path, 'QR_Atolye_${S.appVersion}.apk'));
    await File(source).copy(target.path);
    await SharePlus.instance.share(ShareParams(
      files: [XFile(target.path, mimeType: 'application/vnd.android.package-archive')],
      text: S.appName,
    ));
  }
}
