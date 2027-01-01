package com.mentora.mentora

import android.content.ContentValues
import android.os.Build
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Saves the payments CSV into the phone's Downloads folder.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mentora/downloads")
            .setMethodCallHandler { call, result ->
                val name = call.argument<String>("name")
                val text = call.argument<String>("text")
                if (call.method != "saveCsv" || name == null || text == null) {
                    result.notImplemented()
                } else if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
                    result.error("unsupported", "Needs Android 10 or newer", null)
                } else {
                    try {
                        val values = ContentValues().apply {
                            put(MediaStore.Downloads.DISPLAY_NAME, name)
                            put(MediaStore.Downloads.MIME_TYPE, "text/csv")
                        }
                        val uri = contentResolver.insert(
                            MediaStore.Downloads.EXTERNAL_CONTENT_URI, values
                        )!!
                        contentResolver.openOutputStream(uri)!!.use {
                            it.write(text.toByteArray())
                        }
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("failed", e.message, null)
                    }
                }
            }
    }
}