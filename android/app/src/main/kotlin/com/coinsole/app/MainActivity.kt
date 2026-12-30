package com.coinsole.app

import android.net.Uri
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.Text
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "coinsole/text_recognition")
            .setMethodCallHandler { call, result ->
                if (call.method == "recognize") {
                    recognize(call.arguments as String, result)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun recognize(path: String, result: MethodChannel.Result) {
        thread {
            // Throwable: foto sangat besar dapat memicu OutOfMemoryError saat didekode.
            try {
                val image = InputImage.fromFilePath(applicationContext, Uri.fromFile(File(path)))
                val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
                // Listener tugas ML Kit berjalan di main thread.
                recognizer.process(image)
                    .addOnSuccessListener { result.success(toRows(it, image)) }
                    .addOnFailureListener { result.error("unreadable", it.message, null) }
                    .addOnCompleteListener { recognizer.close() }
            } catch (e: Throwable) {
                runOnUiThread { result.error("unreadable", e.message, null) }
            }
        }
    }

    private fun toRows(text: Text, image: InputImage): List<Map<String, Any>> {
        val sideways = image.rotationDegrees % 180 != 0
        val width = (if (sideways) image.height else image.width).toDouble()
        val height = (if (sideways) image.width else image.height).toDouble()
        return text.textBlocks.flatMap { it.lines }.mapNotNull { line ->
            line.boundingBox?.let { box ->
                mapOf(
                    "text" to line.text,
                    "left" to box.left / width,
                    "top" to box.top / height,
                    "right" to box.right / width,
                    "bottom" to box.bottom / height,
                )
            }
        }
    }
}
