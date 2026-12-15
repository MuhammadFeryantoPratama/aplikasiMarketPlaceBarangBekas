import 'dart:async';

import 'package:get/get.dart';

import '../models/ml_scan_record.dart';
import '../services/revora_api_client.dart';

/// GetX MVC controller managing Smart Listing ML Kit suggestions and scan history.
class MlScanController extends GetxController {
  MlScanController({this._apiClient});

  final RevoraApiClient? _apiClient;

  final RxList<MlScanRecord> history = <MlScanRecord>[
    const MlScanRecord(
      id: 'scan-1',
      featureType: 'IMAGE_LABEL',
      summary: 'Headphone · Elektronik (92%)',
      confidence: 0.92,
      timestampLabel: 'Hari ini · 09:45',
      tags: <String>['#elektronik', '#headphone', '#wireless'],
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

  static const Map<String, MlSuggestion> _photoPresets =
      <String, MlSuggestion>{
    'assets/images/headphones.jpg': MlSuggestion(
      featureLabel: 'Image Labeling + OCR',
      categoryId: 'elektronik',
      categoryName: 'Elektronik',
      brand: 'Sony',
      model: 'WH-1000XM4',
      suggestedPriceMin: 1850000,
      suggestedPriceMax: 2350000,
      confidence: 0.93,
      tags: <String>['#elektronik', '#headphone', '#sony', '#wireless'],
    ),
    'assets/images/camera.jpg': MlSuggestion(
      featureLabel: 'Image Labeling + OCR',
      categoryId: 'elektronik',
      categoryName: 'Elektronik',
      brand: 'Canon',
      model: 'EOS M50 Kit 15-45mm',
      suggestedPriceMin: 4000000,
      suggestedPriceMax: 4700000,
      confidence: 0.90,
      tags: <String>['#kamera', '#mirrorless', '#elektronik', '#canon'],
    ),
    'assets/images/folding_bike.jpg': MlSuggestion(
      featureLabel: 'Image Labeling',
      categoryId: 'hobi',
      categoryName: 'Hobi & Olahraga',
      brand: 'Polygon',
      model: 'Urbano 3',
      suggestedPriceMin: 1650000,
      suggestedPriceMax: 2100000,
      confidence: 0.89,
      tags: <String>['#sepeda', '#olahraga', '#polygon'],
    ),
    'assets/images/office_chair.jpg': MlSuggestion(
      featureLabel: 'Image Labeling',
      categoryId: 'furnitur',
      categoryName: 'Furnitur',
      brand: 'Ergotec',
      model: 'Mesh Pro',
      suggestedPriceMin: 600000,
      suggestedPriceMax: 900000,
      confidence: 0.86,
      tags: <String>['#kursikerja', '#furnitur', '#ergonomis'],
    ),
    'assets/images/denim_jacket.jpg': MlSuggestion(
      featureLabel: 'Image Labeling',
      categoryId: 'fashion',
      categoryName: 'Fashion',
      brand: 'Levis',
      model: 'Classic Fit L',
      suggestedPriceMin: 150000,
      suggestedPriceMax: 240000,
      confidence: 0.87,
      tags: <String>['#jaket', '#denim', '#fashion'],
    ),
    'assets/images/keyboard.jpg': MlSuggestion(
      featureLabel: 'Image Labeling + OCR',
      categoryId: 'elektronik',
      categoryName: 'Elektronik',
      brand: 'Keychron',
      model: 'K2 Wireless',
      suggestedPriceMin: 580000,
      suggestedPriceMax: 780000,
      confidence: 0.91,
      tags: <String>['#keyboard', '#mechanical', '#elektronik'],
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
    ),
  ];

  Future<void> syncFromApi() async {
    final client = _apiClient;
    if (client == null || (client.authToken?.isEmpty ?? true)) {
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
            return MlScanRecord(
              id: (row['id'] ?? '').toString(),
              featureType: (row['feature_type'] ?? 'IMAGE_LABEL').toString(),
              summary: (row['summary'] ?? '').toString(),
              confidence: (row['confidence'] as num?)?.toDouble() ?? 0.9,
              timestampLabel: (row['created_at'] ?? 'Baru saja').toString(),
              tags: tags,
            );
          }),
        );
      }
    } catch (_) {
      // Retain local scan history if offline.
    }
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
        );

    final summary =
        '${suggestion.brand} ${suggestion.model} · ${suggestion.categoryName} (${(suggestion.confidence * 100).round()}%)';

    history.insert(
      0,
      MlScanRecord(
        id: 'scan-${DateTime.now().microsecondsSinceEpoch}',
        featureType: 'IMAGE_LABEL',
        summary: summary,
        confidence: suggestion.confidence,
        timestampLabel: 'Baru saja',
        tags: suggestion.tags,
      ),
    );

    final client = _apiClient;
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
              },
            )
            .catchError((_) => <String, dynamic>{}),
      );
    }

    return suggestion;
  }

  BarcodeCatalogEntry? lookupBarcode(String barcode) {
    final normalized = barcode.trim();
    for (final entry in sampleBarcodes) {
      if (entry.barcode == normalized) {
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

        final client = _apiClient;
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
                  },
                )
                .catchError((_) => <String, dynamic>{}),
          );
        }

        return entry;
      }
    }
    return null;
  }

  void deleteRecord(String recordId) {
    history.removeWhere((record) => record.id == recordId);

    final numericId = int.tryParse(recordId);
    final client = _apiClient;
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
