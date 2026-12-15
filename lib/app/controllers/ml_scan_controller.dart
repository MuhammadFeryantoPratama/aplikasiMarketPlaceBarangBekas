import 'dart:async';

import 'package:get/get.dart';

import '../models/ml_scan_record.dart';
import '../services/ml_kit_processor_service.dart';
import '../services/ml_result_processor.dart';
import '../services/revora_api_client.dart';

/// GetX MVC controller managing Smart Listing Google ML Kit processing,
/// weighted category/attribute/moderation analysis, barcode catalog lookup,
/// price suggestions, and scan history.
class MlScanController extends GetxController {
  MlScanController({
    this.apiClient,
    MlKitProcessorService? mlKitService,
  }) : _mlKitService = mlKitService ?? MlKitProcessorService();

  final RevoraApiClient? apiClient;
  final MlKitProcessorService _mlKitService;

  final RxList<MlScanRecord> history = <MlScanRecord>[
    const MlScanRecord(
      id: 'scan-1',
      featureType: 'IMAGE_LABEL',
      summary: 'Headphone · Elektronik (92%)',
      confidence: 0.92,
      timestampLabel: 'Hari ini · 09:45',
      tags: <String>['#elektronik', '#headphone', '#wireless'],
      accepted: true,
    ),
    const MlScanRecord(
      id: 'scan-2',
      featureType: 'OCR',
      summary: 'Sony WH-1000XM4 · Merek & Model terbaca',
      confidence: 0.88,
      timestampLabel: 'Kemarin · 16:10',
      tags: <String>['#sony', '#audio'],
    ),
  ].obs;

  final RxList<MlLabelMappingRule> labelMappings = <MlLabelMappingRule>[
    ...MlResultProcessor.defaultRules,
  ].obs;

  final RxList<BarcodeCatalogEntry> customCatalogEntries =
      <BarcodeCatalogEntry>[].obs;

  final Rx<PriceSuggestionData?> latestPriceSuggestion =
      Rx<PriceSuggestionData?>(null);

  static const Map<String, String> _categoryNamesBySlug = <String, String>{
    'elektronik': 'Elektronik',
    'hobi': 'Hobi & Olahraga',
    'furnitur': 'Furnitur',
    'fashion': 'Fashion',
  };

  static const Map<String, int> _categoryIdsBySlug = <String, int>{
    'elektronik': 1,
    'hobi': 2,
    'furnitur': 3,
    'fashion': 4,
  };

  static const Map<String, MlSuggestion> _photoPresets =
      <String, MlSuggestion>{
    'assets/images/headphones.jpg': MlSuggestion(
      featureLabel: 'Image Labeling + OCR + Object Detection',
      categoryId: 'elektronik',
      categoryName: 'Elektronik',
      brand: 'Sony',
      model: 'WH-1000XM4',
      suggestedPriceMin: 1850000,
      suggestedPriceMax: 2350000,
      confidence: 0.93,
      tags: <String>['#elektronik', '#headphone', '#sony', '#wireless'],
      detectedLabels: <String>['Headphones (93%)', 'Audio equipment (86%)'],
      extractedOcrText: 'Sony WH-1000XM4 Wireless ANC Bluetooth USB-C',
      extractedSpecs: 'ANC, Bluetooth, USB-C',
      objectCount: 1,
      objectValidationValid: true,
      objectValidationMessage:
          'Foto valid: terdeteksi 1 objek utama dengan jelas.',
      detectedObjectName: 'Headphone Wireless',
      suggestedTitle: 'Sony WH-1000XM4',
    ),
    'assets/images/camera.jpg': MlSuggestion(
      featureLabel: 'Image Labeling + OCR + Object Detection',
      categoryId: 'elektronik',
      categoryName: 'Elektronik',
      brand: 'Canon',
      model: 'EOS M50 Kit 15-45mm',
      suggestedPriceMin: 4000000,
      suggestedPriceMax: 4700000,
      confidence: 0.90,
      tags: <String>['#kamera', '#mirrorless', '#elektronik', '#canon'],
      detectedLabels: <String>['Camera (90%)', 'Lens (84%)'],
      extractedOcrText: 'Canon EOS M50 Kit 15-45mm 24MP',
      extractedSpecs: '15-45mm, 24MP',
      objectCount: 1,
      objectValidationValid: true,
      objectValidationMessage:
          'Foto valid: terdeteksi 1 objek utama dengan jelas.',
      detectedObjectName: 'Kamera Mirrorless',
      suggestedTitle: 'Canon EOS M50 Kit 15-45mm',
    ),
    'assets/images/folding_bike.jpg': MlSuggestion(
      featureLabel: 'Image Labeling + Object Detection',
      categoryId: 'hobi',
      categoryName: 'Hobi & Olahraga',
      brand: 'Polygon',
      model: 'Urbano 3',
      suggestedPriceMin: 1650000,
      suggestedPriceMax: 2100000,
      confidence: 0.89,
      tags: <String>['#sepeda', '#olahraga', '#polygon'],
      detectedLabels: <String>['Bicycle (89%)', 'Sports equipment (81%)'],
      objectCount: 1,
      objectValidationValid: true,
      objectValidationMessage:
          'Foto valid: terdeteksi 1 objek utama dengan jelas.',
      detectedObjectName: 'Sepeda Lipat',
      suggestedTitle: 'Sepeda Lipat Polygon Urbano 3',
    ),
    'assets/images/office_chair.jpg': MlSuggestion(
      featureLabel: 'Image Labeling + Object Detection',
      categoryId: 'furnitur',
      categoryName: 'Furnitur',
      brand: 'Ergotec',
      model: 'Mesh Pro',
      suggestedPriceMin: 600000,
      suggestedPriceMax: 900000,
      confidence: 0.86,
      tags: <String>['#kursikerja', '#furnitur', '#ergonomis'],
      detectedLabels: <String>['Chair (86%)', 'Furniture (82%)'],
      objectCount: 1,
      objectValidationValid: true,
      objectValidationMessage:
          'Foto valid: terdeteksi 1 objek utama dengan jelas.',
      detectedObjectName: 'Kursi Kerja',
      suggestedTitle: 'Kursi Kerja Ergotec Mesh Pro',
    ),
    'assets/images/denim_jacket.jpg': MlSuggestion(
      featureLabel: 'Image Labeling + Object Detection',
      categoryId: 'fashion',
      categoryName: 'Fashion',
      brand: 'Levis',
      model: 'Classic Fit L',
      suggestedPriceMin: 150000,
      suggestedPriceMax: 240000,
      confidence: 0.87,
      tags: <String>['#jaket', '#denim', '#fashion'],
      detectedLabels: <String>['Jacket (87%)', 'Denim (83%)'],
      objectCount: 1,
      objectValidationValid: true,
      objectValidationMessage:
          'Foto valid: terdeteksi 1 objek utama dengan jelas.',
      detectedObjectName: 'Jaket Denim',
      suggestedTitle: 'Jaket Denim Levis Classic Fit L',
    ),
    'assets/images/keyboard.jpg': MlSuggestion(
      featureLabel: 'Image Labeling + OCR + Object Detection',
      categoryId: 'elektronik',
      categoryName: 'Elektronik',
      brand: 'Keychron',
      model: 'K2 Wireless',
      suggestedPriceMin: 580000,
      suggestedPriceMax: 780000,
      confidence: 0.91,
      tags: <String>['#keyboard', '#mechanical', '#elektronik'],
      detectedLabels: <String>['Keyboard (91%)', 'Electronics (80%)'],
      extractedOcrText: 'Keychron K2 Wireless Bluetooth USB-C',
      extractedSpecs: 'Wireless, Bluetooth, USB-C',
      objectCount: 1,
      objectValidationValid: true,
      objectValidationMessage:
          'Foto valid: terdeteksi 1 objek utama dengan jelas.',
      detectedObjectName: 'Keyboard Mekanikal',
      suggestedTitle: 'Keychron K2 Wireless',
    ),
  };

  static const List<BarcodeCatalogEntry> sampleBarcodes =
      <BarcodeCatalogEntry>[
    BarcodeCatalogEntry(
      barcode: '4548736112162',
      title: 'Sony WH-1000XM4 Wireless',
      categoryId: 'elektronik',
      categoryName: 'Elektronik',
      brand: 'Sony',
      model: 'WH-1000XM4',
      suggestedPrice: 2150000,
      description:
          'Headphone wireless ANC Sony WH-1000XM4 kondisi mulus lengkap dengan case.',
      tags: <String>['#sony', '#headphone', '#wireless'],
      specs: 'ANC, Bluetooth 5.0, baterai hingga 30 jam, USB-C.',
    ),
    BarcodeCatalogEntry(
      barcode: '6972546100123',
      title: 'Keyboard Mekanikal Keychron K2',
      categoryId: 'elektronik',
      categoryName: 'Elektronik',
      brand: 'Keychron',
      model: 'K2 V2 Wireless',
      suggestedPrice: 680000,
      description:
          'Keyboard mekanikal 75% Bluetooth & USB-C, switch tactile responsif.',
      tags: <String>['#keyboard', '#keychron', '#elektronik'],
      specs: 'Layout 75%, Bluetooth / USB-C, Gateron Brown Hot-Swappable.',
    ),
  ];

  bool get isNativeAndroidMlSupported =>
      _mlKitService.isNativeAndroidMlSupported;

  Future<void> syncFromApi() async {
    final client = apiClient;
    if (client == null) {
      return;
    }

    try {
      final mappingRes = await client.get('/ml/label-mappings');
      final rawMappings = mappingRes['data'];
      if (rawMappings is List && rawMappings.isNotEmpty) {
        labelMappings.assignAll(
          rawMappings.whereType<Map<String, dynamic>>().map((row) {
            return MlLabelMappingRule(
              label: (row['label'] ?? '').toString(),
              categorySlug: (row['category_slug'] ?? 'elektronik').toString(),
              categoryName: (row['category_name'] ?? 'Elektronik').toString(),
              weight: (row['weight'] as num?)?.toDouble() ?? 1.0,
              minConfidence:
                  (row['min_confidence'] as num?)?.toDouble() ?? 0.50,
            );
          }).toList(),
        );
      }
    } catch (_) {
      // Keep default label mapping rules when offline.
    }

    if (client.authToken?.isEmpty ?? true) {
      return;
    }

    try {
      final response = await client.get('/ml/scan-results');
      final raw = response['data'];
      if (raw is List) {
        history.assignAll(
          raw.whereType<Map<String, dynamic>>().map((row) {
            final rawTags = row['tags'];
            final tags = rawTags is List
                ? rawTags.map((e) => e.toString()).toList()
                : const <String>[];
            final correctedId = row['corrected_category_id'];
            return MlScanRecord(
              id: (row['id'] ?? '').toString(),
              featureType: (row['feature_type'] ?? 'IMAGE_LABEL').toString(),
              summary: (row['summary'] ?? '').toString(),
              confidence: (row['confidence'] as num?)?.toDouble() ?? 0.9,
              timestampLabel: (row['created_at'] ?? 'Baru saja').toString(),
              tags: tags,
              accepted: row['accepted'] as bool?,
              correctedCategoryId: correctedId?.toString(),
            );
          }).toList(),
        );
      }
    } catch (_) {
      // Retain local scan history if offline.
    }
  }

  Future<MlDeviceImage?> pickDeviceImage({
    required bool fromCamera,
    bool fullResolution = false,
  }) {
    return _mlKitService.pickImage(
      fromCamera: fromCamera,
      fullResolution: fullResolution,
    );
  }

  Future<String?> pickAndScanBarcode({required bool fromCamera}) async {
    final image = await _mlKitService.pickImage(
      fromCamera: fromCamera,
      fullResolution: true,
    );
    if (image == null || image.path.isEmpty) {
      return null;
    }
    return _mlKitService.scanBarcodeFromFile(image.path);
  }

  Future<String?> scanBarcodeImage(String filePath) {
    return _mlKitService.scanBarcodeFromFile(filePath);
  }

  Future<MlBarcodeScanOutcome> scanBarcodeDetailed(String filePath) {
    return _mlKitService.scanBarcodeDetailed(filePath);
  }

  Future<String?> pickAndScanQrToken({required bool fromCamera}) async {
    final image = await _mlKitService.pickImage(fromCamera: fromCamera);
    if (image == null || image.path.isEmpty) {
      return null;
    }
    return _mlKitService.scanQrTokenFromFile(image.path);
  }

  /// Runs real Google ML Kit detectors on a camera/gallery photo on Android,
  /// processes raw outputs via [MlResultProcessor], fetches server price
  /// suggestions, and persists both raw and processed results to `/ml/scan-results`.
  Future<MlSuggestion> analyzeDeviceImage(MlDeviceImage image) async {
    final rawOutput = await _mlKitService.analyzeImageFile(image.path);

    if (!rawOutput.isNativeSupported || rawOutput.labels.isEmpty) {
      // Fallback analysis from filename keywords when running on Chrome/Desktop
      // or when native ML Kit returns no confident label.
      final fallbackLabels = _inferFallbackLabelsFromName(image.name);
      final categoryRes = MlResultProcessor.processLabels(
        fallbackLabels,
        rules: labelMappings,
      );
      final ocrRes = MlResultProcessor.processOcrText(
        rawOutput.ocrText.isNotEmpty
            ? rawOutput.ocrText
            : image.name.replaceAll('_', ' ').replaceAll('.jpg', ''),
      );
      final objRes = MlResultProcessor.evaluateObjectDetection(
        objectCount: rawOutput.isNativeSupported ? rawOutput.objectCount : 1,
        primaryLabels: rawOutput.objectLabels,
      );

      final note = !rawOutput.isNativeSupported
          ? 'Berjalan di non-Android: deteksi objek ML Kit aktif native di HP/Emulator Android. Anda tetap bisa melengkapi detail barang.'
          : (rawOutput.diagnostic.isNotEmpty
              ? rawOutput.diagnostic
              : 'Objek belum terdeteksi spesifik; gunakan hasil awal atau arahkan kamera lebih dekat ke benda.');

      return _finalizeAndPersistAnalysis(
        featureLabel: rawOutput.isNativeSupported
            ? 'Scan Benda ML Kit'
            : 'Smart Listing Analisis',
        categoryRes: categoryRes,
        ocrRes: ocrRes,
        objRes: objRes,
        rawLabels: fallbackLabels,
        diagnosticNote: note,
      );
    }

    final categoryRes = MlResultProcessor.processLabels(
      rawOutput.labels,
      rules: labelMappings,
    );
    final ocrRes = MlResultProcessor.processOcrText(rawOutput.ocrText);
    final objRes = MlResultProcessor.evaluateObjectDetection(
      objectCount: rawOutput.objectCount > 0 ? rawOutput.objectCount : 1,
      primaryLabels: rawOutput.objectLabels,
    );

    return _finalizeAndPersistAnalysis(
      featureLabel: 'Google ML Kit · Scan Benda + OCR + Object',
      categoryRes: categoryRes,
      ocrRes: ocrRes,
      objRes: objRes,
      rawLabels: rawOutput.labels,
      diagnosticNote: rawOutput.diagnostic,
    );
  }

  List<MlLabelScore> _inferFallbackLabelsFromName(String filename) {
    final lower = filename.toLowerCase();
    if (lower.contains('headphone') || lower.contains('sony')) {
      return const <MlLabelScore>[
        MlLabelScore(label: 'Headphones', confidence: 0.90),
        MlLabelScore(label: 'Audio equipment', confidence: 0.82),
      ];
    }
    if (lower.contains('laptop') || lower.contains('notebook')) {
      return const <MlLabelScore>[
        MlLabelScore(label: 'Laptop', confidence: 0.89),
      ];
    }
    if (lower.contains('phone') || lower.contains('hp')) {
      return const <MlLabelScore>[
        MlLabelScore(label: 'Mobile phone', confidence: 0.88),
      ];
    }
    if (lower.contains('keyboard')) {
      return const <MlLabelScore>[
        MlLabelScore(label: 'Keyboard', confidence: 0.90),
      ];
    }
    if (lower.contains('cam') || lower.contains('canon')) {
      return const <MlLabelScore>[
        MlLabelScore(label: 'Camera', confidence: 0.88),
      ];
    }
    if (lower.contains('bike') || lower.contains('sepeda')) {
      return const <MlLabelScore>[
        MlLabelScore(label: 'Bicycle', confidence: 0.88),
      ];
    }
    if (lower.contains('chair') || lower.contains('kursi')) {
      return const <MlLabelScore>[
        MlLabelScore(label: 'Chair', confidence: 0.86),
      ];
    }
    if (lower.contains('table') || lower.contains('meja')) {
      return const <MlLabelScore>[
        MlLabelScore(label: 'Desk', confidence: 0.85),
      ];
    }
    if (lower.contains('jacket') || lower.contains('jaket')) {
      return const <MlLabelScore>[
        MlLabelScore(label: 'Jacket', confidence: 0.86),
      ];
    }
    if (lower.contains('shoe') || lower.contains('sepatu')) {
      return const <MlLabelScore>[
        MlLabelScore(label: 'Sneakers', confidence: 0.87),
      ];
    }
    if (lower.contains('bag') || lower.contains('tas')) {
      return const <MlLabelScore>[
        MlLabelScore(label: 'Backpack', confidence: 0.86),
      ];
    }
    if (lower.contains('watch') || lower.contains('jam')) {
      return const <MlLabelScore>[
        MlLabelScore(label: 'Watch', confidence: 0.87),
      ];
    }
    return const <MlLabelScore>[
      MlLabelScore(label: 'Electronics', confidence: 0.76),
    ];
  }

  Future<MlSuggestion> _finalizeAndPersistAnalysis({
    required String featureLabel,
    required MlProcessedCategoryResult categoryRes,
    required MlProcessedOcrResult ocrRes,
    required MlObjectValidationResult objRes,
    required List<MlLabelScore> rawLabels,
    String diagnosticNote = '',
  }) async {
    final priceStats = await fetchPriceSuggestion(
      categoryId: categoryRes.categorySlug,
      brand: ocrRes.extractedBrand,
    );

    final minPrice = priceStats?.p25Price ?? 250000;
    final maxPrice = priceStats?.p75Price ?? 650000;
    final confidencePct = (categoryRes.confidence * 100).round();
    final suggestedTitle = MlResultProcessor.buildSuggestedTitle(
      objectName: categoryRes.detectedObjectName,
      brand: ocrRes.extractedBrand,
      model: ocrRes.extractedModel,
    );
    final summary =
        '$suggestedTitle · ${categoryRes.categoryName} ($confidencePct%)';

    final localId = 'scan-${DateTime.now().microsecondsSinceEpoch}';
    history.insert(
      0,
      MlScanRecord(
        id: localId,
        featureType: 'IMAGE_LABEL',
        summary: summary,
        confidence: categoryRes.confidence,
        timestampLabel: 'Baru saja',
        tags: categoryRes.tags,
      ),
    );

    String? persistedId;
    final client = apiClient;
    if (client != null && (client.authToken?.isNotEmpty ?? false)) {
      try {
        final res = await client.post(
          '/ml/scan-results',
          body: <String, dynamic>{
            'feature_type': 'IMAGE_LABEL',
            'summary': summary,
            'confidence': categoryRes.confidence,
            'tags': categoryRes.tags,
            'raw_result': <String, dynamic>{
              'labels': rawLabels
                  .map(
                    (e) => <String, dynamic>{
                      'label': e.label,
                      'confidence': e.confidence,
                    },
                  )
                  .toList(),
              'ocr_text': ocrRes.normalizedText,
              'object_count': objRes.objectCount,
            },
            'processed_result': <String, dynamic>{
              'object_name': categoryRes.detectedObjectName,
              'suggested_title': suggestedTitle,
              'category_slug': categoryRes.categorySlug,
              'is_primary': categoryRes.isPrimaryAccepted,
              'brand': ocrRes.extractedBrand,
              'model': ocrRes.extractedModel,
              'specs': ocrRes.extractedSpecs,
              'has_contact_warning': ocrRes.hasContactInfo,
              'object_valid': objRes.isValid,
            },
          },
        );
        final serverId = res['data']?['id']?.toString();
        if (serverId != null && serverId.isNotEmpty) {
          persistedId = serverId;
          history.assignAll(
            history
                .map(
                  (r) => r.id == localId
                      ? MlScanRecord(
                          id: serverId,
                          featureType: r.featureType,
                          summary: r.summary,
                          confidence: r.confidence,
                          timestampLabel: r.timestampLabel,
                          tags: r.tags,
                        )
                      : r,
                )
                .toList(),
          );
        }
      } catch (_) {
        // Keep local scan record when offline.
      }
    }

    return MlSuggestion(
      featureLabel: featureLabel,
      categoryId: categoryRes.categorySlug,
      categoryName: categoryRes.categoryName,
      brand: ocrRes.extractedBrand.isEmpty ? 'Generic' : ocrRes.extractedBrand,
      model: ocrRes.extractedModel,
      suggestedPriceMin: minPrice,
      suggestedPriceMax: maxPrice,
      confidence: categoryRes.confidence,
      tags: categoryRes.tags,
      detectedLabels: rawLabels
          .map((e) => '${e.label} (${(e.confidence * 100).round()}%)')
          .toList(),
      extractedOcrText: ocrRes.normalizedText,
      extractedSpecs: ocrRes.extractedSpecs,
      hasContactWarning: ocrRes.hasContactInfo,
      detectedContacts: ocrRes.detectedContacts,
      objectCount: objRes.objectCount,
      objectValidationValid: objRes.isValid,
      objectValidationMessage: objRes.validationMessage,
      isPrimaryMatch: categoryRes.isPrimaryAccepted,
      lastScanRecordId: persistedId ?? localId,
      detectedObjectName: categoryRes.detectedObjectName,
      suggestedTitle: suggestedTitle,
      diagnosticNote: diagnosticNote,
    );
  }

  MlSuggestion analyzePhotoAsset(String imageAsset) {
    final suggestion = _photoPresets[imageAsset] ??
        const MlSuggestion(
          featureLabel: 'Image Labeling',
          categoryId: 'elektronik',
          categoryName: 'Elektronik',
          brand: 'Generic',
          model: 'Standard',
          suggestedPriceMin: 250000,
          suggestedPriceMax: 500000,
          confidence: 0.78,
          tags: <String>['#barangbekas', '#revora'],
          objectValidationMessage:
              'Foto valid: terdeteksi 1 objek utama dengan jelas.',
        );

    final summary =
        '${suggestion.brand} ${suggestion.model} · ${suggestion.categoryName} (${(suggestion.confidence * 100).round()}%)';

    final localId = 'scan-${DateTime.now().microsecondsSinceEpoch}';
    history.insert(
      0,
      MlScanRecord(
        id: localId,
        featureType: 'IMAGE_LABEL',
        summary: summary,
        confidence: suggestion.confidence,
        timestampLabel: 'Baru saja',
        tags: suggestion.tags,
      ),
    );

    final client = apiClient;
    if (client != null && (client.authToken?.isNotEmpty ?? false)) {
      unawaited(
        client
            .post(
              '/ml/scan-results',
              body: <String, dynamic>{
                'feature_type': 'IMAGE_LABEL',
                'summary': summary,
                'confidence': suggestion.confidence,
                'tags': suggestion.tags,
                'processed_result': <String, dynamic>{
                  'category_slug': suggestion.categoryId,
                  'brand': suggestion.brand,
                  'model': suggestion.model,
                },
              },
            )
            .catchError((_) => <String, dynamic>{}),
      );
    }

    return MlSuggestion(
      featureLabel: suggestion.featureLabel,
      categoryId: suggestion.categoryId,
      categoryName: suggestion.categoryName,
      brand: suggestion.brand,
      model: suggestion.model,
      suggestedPriceMin: suggestion.suggestedPriceMin,
      suggestedPriceMax: suggestion.suggestedPriceMax,
      confidence: suggestion.confidence,
      tags: suggestion.tags,
      detectedLabels: suggestion.detectedLabels,
      extractedOcrText: suggestion.extractedOcrText,
      extractedSpecs: suggestion.extractedSpecs,
      hasContactWarning: suggestion.hasContactWarning,
      detectedContacts: suggestion.detectedContacts,
      objectCount: suggestion.objectCount,
      objectValidationValid: suggestion.objectValidationValid,
      objectValidationMessage: suggestion.objectValidationMessage,
      isPrimaryMatch: suggestion.isPrimaryMatch,
      lastScanRecordId: localId,
      detectedObjectName: suggestion.detectedObjectName,
      suggestedTitle: suggestion.suggestedTitle,
      diagnosticNote: suggestion.diagnosticNote,
    );
  }

  Future<void> submitScanFeedback({
    required String scanRecordId,
    required bool accepted,
    String? correctedCategorySlug,
    String? productId,
  }) async {
    history.assignAll(
      history
          .map(
            (item) => item.id == scanRecordId
                ? MlScanRecord(
                    id: item.id,
                    featureType: item.featureType,
                    summary: item.summary,
                    confidence: item.confidence,
                    timestampLabel: item.timestampLabel,
                    tags: item.tags,
                    accepted: accepted,
                    correctedCategoryId: correctedCategorySlug,
                  )
                : item,
          )
          .toList(),
    );

    final numericScanId = int.tryParse(scanRecordId);
    final client = apiClient;
    if (numericScanId == null ||
        client == null ||
        (client.authToken?.isEmpty ?? true)) {
      return;
    }

    try {
      await client.patch(
        '/ml/scan-results/$numericScanId',
        body: <String, dynamic>{
          'accepted': accepted,
          if (correctedCategorySlug != null)
            'corrected_category_id': _categoryIdsBySlug[correctedCategorySlug],
          if (productId != null && int.tryParse(productId) != null)
            'product_id': int.parse(productId),
        },
      );
    } catch (_) {
      // Keep local feedback state if offline.
    }
  }

  Future<PriceSuggestionData?> fetchPriceSuggestion({
    required String categoryId,
    String brand = '',
    String condition = '',
  }) async {
    final client = apiClient;
    if (client == null) {
      return null;
    }

    try {
      final response = await client.get(
        '/price-suggestions',
        queryParameters: <String, String>{
          'category_slug': categoryId,
          if (brand.trim().isNotEmpty) 'brand': brand.trim(),
          if (condition.trim().isNotEmpty) 'condition': condition.trim(),
        },
      );
      final data = response['data'];
      if (data is Map<String, dynamic>) {
        final parsed = PriceSuggestionData(
          sampleCount: (data['sample_count'] as num?)?.toInt() ?? 0,
          hasEnoughSamples: data['has_enough_samples'] == true,
          minPrice: (data['min_price'] as num?)?.toInt() ?? 150000,
          p25Price: (data['p25_price'] as num?)?.toInt() ?? 250000,
          medianPrice: (data['median_price'] as num?)?.toInt() ?? 450000,
          p75Price: (data['p75_price'] as num?)?.toInt() ?? 750000,
          maxPrice: (data['max_price'] as num?)?.toInt() ?? 1200000,
          note: (data['note'] ?? '').toString(),
        );
        latestPriceSuggestion.value = parsed;
        return parsed;
      }
    } catch (_) {
      // Ignore network errors cleanly.
    }
    return null;
  }

  BarcodeCatalogEntry? lookupBarcode(String barcode) {
    final normalized = barcode.trim();
    final combined = <BarcodeCatalogEntry>[
      ...customCatalogEntries,
      ...sampleBarcodes,
    ];
    for (final entry in combined) {
      if (entry.barcode == normalized) {
        _recordBarcodeHistory(entry);
        return entry;
      }
    }
    return null;
  }

  /// Checks CI4 `/api/catalog/barcode/{code}` first (including duplicate listing
  /// count) and falls back cleanly to local sample/custom catalog entries offline.
  Future<BarcodeCatalogEntry?> lookupBarcodeAsync(String barcode) async {
    final normalized = barcode.trim();
    if (normalized.isEmpty) {
      return null;
    }

    final client = apiClient;
    if (client != null) {
      try {
        final response = await client.get('/catalog/barcode/$normalized');
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          final slug =
              (data['category_slug'] ?? 'elektronik').toString();
          final catName =
              (data['category_name'] ?? _categoryNamesBySlug[slug] ?? 'Elektronik')
                  .toString();
          final entry = BarcodeCatalogEntry(
            barcode: (data['barcode'] ?? normalized).toString(),
            title: (data['name'] ?? data['title'] ?? '').toString(),
            categoryId: slug,
            categoryName: catName,
            brand: (data['brand'] ?? '').toString(),
            model: (data['model'] ?? '').toString(),
            suggestedPrice: (data['price'] as num?)?.toInt() ?? 450000,
            description:
                (data['specs'] ?? data['description'] ?? '').toString(),
            tags: <String>[
              '#${(data['brand'] ?? 'revora').toString().toLowerCase().replaceAll(' ', '')}',
              '#$slug',
            ],
            specs: (data['specs'] ?? '').toString(),
            duplicateActiveCount:
                (data['duplicate_active_count'] as num?)?.toInt() ?? 0,
            duplicateWarning: data['duplicate_warning'] == true,
          );
          _recordBarcodeHistory(entry);
          return entry;
        }
      } catch (_) {
        // Fallback to local catalog when API unreachable or 404.
      }
    }

    return lookupBarcode(normalized);
  }

  Future<BarcodeCatalogEntry?> contributeCatalogEntry({
    required String barcode,
    required String brand,
    required String name,
    required String categoryId,
    String specs = '',
  }) async {
    final normalized = barcode.trim();
    if (normalized.isEmpty || brand.trim().isEmpty || name.trim().isEmpty) {
      return null;
    }

    final entry = BarcodeCatalogEntry(
      barcode: normalized,
      title: name.trim(),
      categoryId: categoryId,
      categoryName: _categoryNamesBySlug[categoryId] ?? 'Elektronik',
      brand: brand.trim(),
      model: '',
      suggestedPrice: 500000,
      description: specs.trim().isNotEmpty
          ? specs.trim()
          : '$brand $name · ditambahkan ke katalog oleh penjual.',
      tags: <String>[
        '#${brand.trim().toLowerCase().replaceAll(' ', '')}',
        '#$categoryId',
      ],
      specs: specs.trim(),
    );

    customCatalogEntries.insert(0, entry);
    _recordBarcodeHistory(entry);

    final client = apiClient;
    if (client != null && (client.authToken?.isNotEmpty ?? false)) {
      try {
        await client.post(
          '/catalog',
          body: <String, dynamic>{
            'barcode': entry.barcode,
            'brand': entry.brand,
            'name': entry.title,
            'category_slug': entry.categoryId,
            'specs': entry.specs,
          },
        );
      } catch (_) {
        // Keep local catalog entry if offline.
      }
    }

    return entry;
  }

  void _recordBarcodeHistory(BarcodeCatalogEntry entry) {
    final summary = 'Barcode ${entry.barcode} · ${entry.title}';
    history.insert(
      0,
      MlScanRecord(
        id: 'scan-${DateTime.now().microsecondsSinceEpoch}',
        featureType: 'BARCODE',
        summary: summary,
        confidence: 1.0,
        timestampLabel: 'Baru saja',
        tags: entry.tags,
      ),
    );

    final client = apiClient;
    if (client != null && (client.authToken?.isNotEmpty ?? false)) {
      unawaited(
        client
            .post(
              '/ml/scan-results',
              body: <String, dynamic>{
                'feature_type': 'BARCODE',
                'summary': summary,
                'confidence': 1.0,
                'tags': entry.tags,
                'processed_result': <String, dynamic>{
                  'barcode': entry.barcode,
                  'duplicate_warning': entry.duplicateWarning,
                },
              },
            )
            .catchError((_) => <String, dynamic>{}),
      );
    }
  }

  void deleteRecord(String recordId) {
    history.removeWhere((record) => record.id == recordId);

    final numericId = int.tryParse(recordId);
    final client = apiClient;
    if (numericId != null &&
        client != null &&
        (client.authToken?.isNotEmpty ?? false)) {
      unawaited(
        client
            .delete('/ml/scan-results/$numericId')
            .catchError((_) => <String, dynamic>{}),
      );
    }
  }
}
