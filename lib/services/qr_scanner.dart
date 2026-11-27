import 'package:flutter/services.dart';

/// Camera QR scanning via the bundled open-source ZXing scanner (no network).
class QrScanner {
  static const MethodChannel _channel = MethodChannel('qr_atolye/files');

  /// Returns the scanned text, or null if the user backed out.
  static Future<String?> scan({required String prompt}) async {
    try {
      return await _channel.invokeMethod<String>('scanQr', {'prompt': prompt});
    } on PlatformException {
      return null;
    }
  }

  /// Hands a link to the browser; this app itself never touches the network.
  static Future<bool> openUrl(String url) async {
    try {
      return await _channel.invokeMethod<bool>('openUrl', {'url': url}) ?? false;
    } on PlatformException {
      return false;
    }
  }

  static bool isWebUrl(String text) {
    final uri = Uri.tryParse(text.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }
}
