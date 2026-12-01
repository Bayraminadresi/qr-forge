package io.github.bayraminadresi.qrforge

import android.app.Activity
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import com.journeyapps.barcodescanner.ScanIntentResult
import com.journeyapps.barcodescanner.ScanOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var initialText: String? = null

    // Pending "save as" request (Storage Access Framework, no permission needed).
    private var pendingResult: MethodChannel.Result? = null
    private var pendingBytes: ByteArray? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        initialText = extractText(intent)
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "qr_forge/share")
        ch.setMethodCallHandler { call, result ->
            if (call.method == "getInitialText") {
                result.success(initialText)
                initialText = null
            } else {
                result.notImplemented()
            }
        }
        channel = ch

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "qr_forge/files")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "pngToJpg" -> {
                        val png = call.argument<ByteArray>("bytes")
                        val quality = call.argument<Int>("quality") ?: 95
                        if (png == null) {
                            result.error("ARG", "bytes missing", null)
                            return@setMethodCallHandler
                        }
                        val bmp = BitmapFactory.decodeByteArray(png, 0, png.size)
                        if (bmp == null) {
                            result.error("DECODE", "PNG decode failed", null)
                            return@setMethodCallHandler
                        }
                        val out = ByteArrayOutputStream()
                        bmp.compress(Bitmap.CompressFormat.JPEG, quality, out)
                        bmp.recycle()
                        result.success(out.toByteArray())
                    }
                    "saveDocument" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val name = call.argument<String>("name") ?: "qr"
                        val mime = call.argument<String>("mime") ?: "application/octet-stream"
                        if (bytes == null) {
                            result.error("ARG", "bytes missing", null)
                            return@setMethodCallHandler
                        }
                        pendingResult?.success("cancelled")
                        pendingResult = result
                        pendingBytes = bytes
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = mime
                            putExtra(Intent.EXTRA_TITLE, name)
                        }
                        @Suppress("DEPRECATION")
                        startActivityForResult(intent, SAVE_REQUEST)
                    }
                    "scanQr" -> {
                        pendingScan?.success(null)
                        pendingScan = result
                        val options = ScanOptions()
                            .setDesiredBarcodeFormats(ScanOptions.QR_CODE)
                            .setPrompt(call.argument<String>("prompt") ?: "")
                            .setBeepEnabled(false)
                            .setOrientationLocked(false)
                        @Suppress("DEPRECATION")
                        startActivityForResult(options.createScanIntent(this), SCAN_REQUEST)
                    }
                    "appIcon" -> {
                        // The launcher icon as PNG, so the first-run tour shows exactly the home screen icon.
                        val size = call.argument<Int>("size") ?: 432
                        val icon = packageManager.getApplicationIcon(packageName)
                        val bmp = android.graphics.Bitmap.createBitmap(size, size, android.graphics.Bitmap.Config.ARGB_8888)
                        val canvas = android.graphics.Canvas(bmp)
                        icon.setBounds(0, 0, size, size)
                        icon.draw(canvas)
                        val out = java.io.ByteArrayOutputStream()
                        bmp.compress(android.graphics.Bitmap.CompressFormat.PNG, 100, out)
                        result.success(out.toByteArray())
                    }
                    "apkPath" -> result.success(applicationInfo.sourceDir)
                    "openUrl" -> {
                        val url = call.argument<String>("url")
                        try {
                            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
                            result.success(true)
                        } catch (e: Exception) {
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private var pendingScan: MethodChannel.Result? = null

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == SCAN_REQUEST) {
            val scan = pendingScan ?: return
            pendingScan = null
            scan.success(ScanIntentResult.parseActivityResult(resultCode, data).contents)
            return
        }
        if (requestCode != SAVE_REQUEST) return
        val result = pendingResult ?: return
        val bytes = pendingBytes
        pendingResult = null
        pendingBytes = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null || bytes == null) {
            result.success("cancelled")
            return
        }
        try {
            contentResolver.openOutputStream(uri)?.use { it.write(bytes) }
                ?: throw IllegalStateException("no stream")
            result.success("saved")
        } catch (e: Exception) {
            result.success("failed")
        }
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

    companion object {
        private const val SAVE_REQUEST = 4242
        private const val SCAN_REQUEST = 4243
    }
}
