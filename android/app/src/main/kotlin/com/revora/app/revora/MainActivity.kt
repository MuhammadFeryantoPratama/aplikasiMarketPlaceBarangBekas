package com.revora.app.revora

import android.net.Uri
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.objects.ObjectDetection
import com.google.mlkit.vision.objects.defaults.ObjectDetectorOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    companion object {
        private const val OBJECT_DETECTION_CHANNEL = "com.revora.app.revora/ml_object_detection"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            OBJECT_DETECTION_CHANNEL,
        ).setMethodCallHandler { call, result ->
            if (call.method != "detectObjects") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            val filePath = call.argument<String>("filePath")?.trim().orEmpty()
            if (filePath.isEmpty()) {
                result.error("INVALID_ARGS", "Path gambar tidak boleh kosong.", null)
                return@setMethodCallHandler
            }

            val file = File(filePath)
            if (!file.exists()) {
                result.error("FILE_NOT_FOUND", "File gambar tidak ditemukan: $filePath", null)
                return@setMethodCallHandler
            }

            try {
                val image = InputImage.fromFilePath(applicationContext, Uri.fromFile(file))
                val options = ObjectDetectorOptions.Builder()
                    .setDetectorMode(ObjectDetectorOptions.SINGLE_IMAGE_MODE)
                    .enableMultipleObjects()
                    .enableClassification()
                    .build()

                val objectDetector = ObjectDetection.getClient(options)
                objectDetector.process(image)
                    .addOnSuccessListener { detectedObjects ->
                        val labels = mutableListOf<Map<String, Any>>()
                        for (detectedObject in detectedObjects) {
                            for (label in detectedObject.labels) {
                                labels.add(
                                    mapOf(
                                        "text" to label.text,
                                        "confidence" to label.confidence.toDouble(),
                                        "index" to label.index,
                                    ),
                                )
                            }
                        }
                        result.success(
                            mapOf(
                                "objectCount" to detectedObjects.size,
                                "labels" to labels,
                            ),
                        )
                    }
                    .addOnFailureListener { e ->
                        result.error(
                            "MLKIT_OBJECT_DETECTION_FAILED",
                            e.localizedMessage ?: "Gagal memproses deteksi objek.",
                            null,
                        )
                    }
                    .addOnCompleteListener {
                        objectDetector.close()
                    }
            } catch (e: Exception) {
                result.error(
                    "MLKIT_INPUT_ERROR",
                    e.localizedMessage ?: "Gagal membaca gambar untuk deteksi objek.",
                    null,
                )
            }
        }
    }
}
