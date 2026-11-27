package com.qratolye.qr_atolye

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var initialText: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        initialText = extractText(intent)
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "qr_atolye/share")
        ch.setMethodCallHandler { call, result ->
            if (call.method == "getInitialText") {
                result.success(initialText)
                initialText = null
            } else {
                result.notImplemented()
            }
        }
        channel = ch
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val text = extractText(intent)
        if (text != null) {
            channel?.invokeMethod("onSharedText", text)
        }
    }

    private fun extractText(intent: Intent?): String? {
        if (intent == null) return null
        if (intent.action != Intent.ACTION_SEND) return null
        if (intent.type != "text/plain") return null
        return intent.getStringExtra(Intent.EXTRA_TEXT)
    }
}
