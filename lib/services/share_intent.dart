import 'package:flutter/services.dart';

/// Başka uygulamanın "Paylaş" menüsünden gelen metni alır.
class ShareIntent {
  static const MethodChannel _channel = MethodChannel('qr_atolye/share');

  static Future<void> init(void Function(String text) onText) async {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onSharedText') {
        final text = call.arguments;
        if (text is String && text.isNotEmpty) onText(text);
      }
      return null;
    });
    try {
      final initial = await _channel.invokeMethod<String>('getInitialText');
      if (initial != null && initial.isNotEmpty) onText(initial);
    } on PlatformException {
      // yok say
    } on MissingPluginException {
      // yok say
    }
  }
}
