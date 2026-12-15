import 'package:flutter/foundation.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import 'ml_result_processor.dart';

/// Image selected from device camera or gallery via `image_picker`.
class MlDeviceImage {
  const MlDeviceImage({
    required this.path,
    required this.name,
    this.bytes,
  });

  final String path;
  final String name;
  final Uint8List? bytes;
}

/// Raw combined output produced by native Google ML Kit detectors.
class MlRawDeviceOutput {
  const MlRawDeviceOutput({
    required this.isNativeSupported,
    this.labels = const <MlLabelScore>[],
    this.ocrText = '',
    this.barcodes = const <String>[],
    this.objectCount = 1,
    this.objectLabels = const <String>[],
  });

  final bool isNativeSupported;
  final List<MlLabelScore> labels;
  final String ocrText;
  final List<String> barcodes;
  final int objectCount;
  final List<String> objectLabels;
}

/// Result of scanning a barcode image with ML Kit Barcode + OCR fallback.
class MlBarcodeScanOutcome {
  const MlBarcodeScanOutcome({
    this.code,
    this.method = '',
    this.diagnostic = '',
  });

  final String? code;
  final String method;
  final String diagnostic;
}

/// Hardware/native wrapper integrating `image_picker` + all four
/// `google_mlkit_*` plugins on Android while failing gracefully on Web/Tests.
class MlKitProcessorService {
  MlKitProcessorService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  bool get isNativeAndroidMlSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<MlDeviceImage?> pickImage({
    required bool fromCamera,
    bool fullResolution = false,
  }) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: fullResolution ? null : 85,
        maxWidth: fullResolution ? null : 1600,
      );
      if (file == null) {
        return null;
      }
      final Uint8List bytes = await file.readAsBytes();
      return MlDeviceImage(
        path: file.path,
        name: file.name,
        bytes: bytes,
      );
    } catch (_) {
      return null;
    }
  }

  /// Runs Google ML Kit Image Labeling, OCR Text Recognition, Barcode Scanning,
  /// and Object Detection on [filePath].
  Future<MlRawDeviceOutput> analyzeImageFile(String filePath) async {
    if (!isNativeAndroidMlSupported || filePath.trim().isEmpty) {
      return const MlRawDeviceOutput(isNativeSupported: false);
    }

    final inputImage = InputImage.fromFilePath(filePath);
    final labeler = ImageLabeler(
      options: ImageLabelerOptions(
        confidenceThreshold: MlResultProcessor.labelMinConfidence,
      ),
    );
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final barcodeScanner = BarcodeScanner(
      formats: const <BarcodeFormat>[BarcodeFormat.all],
    );
    final objectDetector = ObjectDetector(
      options: ObjectDetectorOptions(
        mode: DetectionMode.single,
        classifyObjects: true,
        multipleObjects: true,
      ),
    );

    try {
      final rawLabels = await labeler.processImage(inputImage);
      final recognizedText = await textRecognizer.processImage(inputImage);
      final detectedBarcodes = await barcodeScanner.processImage(inputImage);
      final detectedObjects = await objectDetector.processImage(inputImage);

      final labels = rawLabels
          .map(
            (item) => MlLabelScore(
              label: item.label,
              confidence: item.confidence,
            ),
          )
          .toList();

      final barcodes = detectedBarcodes
          .map((code) => (code.rawValue ?? code.displayValue ?? '').trim())
          .where((value) => value.isNotEmpty)
          .toList();

      final objectLabels = <String>[];
      for (final obj in detectedObjects) {
        for (final lbl in obj.labels) {
          if (lbl.confidence >= MlResultProcessor.labelMinConfidence) {
            objectLabels.add(lbl.text);
          }
        }
      }

      return MlRawDeviceOutput(
        isNativeSupported: true,
        labels: labels,
        ocrText: recognizedText.text,
        barcodes: barcodes,
        objectCount: detectedObjects.length,
        objectLabels: objectLabels.toSet().toList(),
      );
    } catch (_) {
      return const MlRawDeviceOutput(isNativeSupported: false);
    } finally {
      await Future.wait(<Future<void>>[
        labeler.close(),
        textRecognizer.close(),
        barcodeScanner.close(),
        objectDetector.close(),
      ]);
    }
  }

  Future<MlBarcodeScanOutcome> scanBarcodeDetailed(String filePath) async {
    if (!isNativeAndroidMlSupported) {
      return const MlBarcodeScanOutcome(
        diagnostic: 'Platform saat ini bukan Android native.',
      );
    }
    if (filePath.trim().isEmpty) {
      return const MlBarcodeScanOutcome(
        diagnostic: 'Path foto tidak tersedia.',
      );
    }

    final inputImage = InputImage.fromFilePath(filePath);
    final scanner = BarcodeScanner(
      formats: const <BarcodeFormat>[BarcodeFormat.all],
    );
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

    final errors = <String>[];
    String ocrPreview = '';

    try {
      try {
        final results = await scanner.processImage(inputImage);
        for (final barcode in results) {
          final value = (barcode.rawValue ?? barcode.displayValue ?? '').trim();
          if (value.isNotEmpty) {
            return MlBarcodeScanOutcome(
              code: value,
              method: 'ML Kit Barcode',
            );
          }
        }
      } catch (e) {
        errors.add('BarcodeScanner: $e');
      }

      // Fallback: if barcode bars are cropped/blurry, read EAN/UPC digits via ML Kit OCR.
      try {
        final recognized = await textRecognizer.processImage(inputImage);
        ocrPreview = recognized.text.trim();
        final compactDigits = ocrPreview
            .replaceAll(RegExp(r'\s+'), '')
            .replaceAll('|', '')
            .replaceAll('-', '');
        final match = RegExp(r'\d{8,14}').firstMatch(compactDigits);
        if (match != null) {
          return MlBarcodeScanOutcome(
            code: match.group(0),
            method: 'ML Kit OCR',
          );
        }
      } catch (e) {
        errors.add('OCR: $e');
      }

      final detailParts = <String>[
        if (errors.isNotEmpty) errors.join('; '),
        if (ocrPreview.isNotEmpty) 'OCR teks: "$ocrPreview"',
      ];
      return MlBarcodeScanOutcome(
        diagnostic: detailParts.isEmpty
            ? 'Tidak ditemukan barcode maupun 8-14 digit angka pada foto.'
            : detailParts.join(' | '),
      );
    } finally {
      await Future.wait(<Future<void>>[
        scanner.close(),
        textRecognizer.close(),
      ]);
    }
  }

  Future<String?> scanBarcodeFromFile(String filePath) async {
    final outcome = await scanBarcodeDetailed(filePath);
    return outcome.code;
  }

  Future<String?> scanQrTokenFromFile(String filePath) async {
    if (!isNativeAndroidMlSupported || filePath.trim().isEmpty) {
      return null;
    }

    final inputImage = InputImage.fromFilePath(filePath);
    final scanner = BarcodeScanner(
      formats: const <BarcodeFormat>[
        BarcodeFormat.qrCode,
        BarcodeFormat.all,
      ],
    );
    try {
      final results = await scanner.processImage(inputImage);
      for (final barcode in results) {
        final value = (barcode.rawValue ?? barcode.displayValue ?? '').trim();
        if (value.isNotEmpty) {
          return value;
        }
      }
      return null;
    } catch (_) {
      return null;
    } finally {
      await scanner.close();
    }
  }
}
