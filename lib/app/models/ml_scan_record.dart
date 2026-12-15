/// Suggested attributes derived from Smart Listing ML Kit analysis.
class MlSuggestion {
  const MlSuggestion({
    required this.featureLabel,
    required this.categoryId,
    required this.categoryName,
    required this.brand,
    required this.model,
    required this.suggestedPriceMin,
    required this.suggestedPriceMax,
    required this.confidence,
    required this.tags,
    this.detectedLabels = const <String>[],
    this.extractedOcrText = '',
    this.extractedSpecs = '',
    this.hasContactWarning = false,
    this.detectedContacts = const <String>[],
    this.objectCount = 1,
    this.objectValidationValid = true,
    this.objectValidationMessage = '',
    this.isPrimaryMatch = true,
    this.detectedBarcodes = const <String>[],
    this.lastScanRecordId,
    this.detectedObjectName = 'Barang Bekas',
    this.suggestedTitle = '',
    this.diagnosticNote = '',
  });

  final String featureLabel;
  final String categoryId;
  final String categoryName;
  final String brand;
  final String model;
  final int suggestedPriceMin;
  final int suggestedPriceMax;
  final double confidence;
  final List<String> tags;
  final List<String> detectedLabels;
  final String extractedOcrText;
  final String extractedSpecs;
  final bool hasContactWarning;
  final List<String> detectedContacts;
  final int objectCount;
  final bool objectValidationValid;
  final String objectValidationMessage;
  final bool isPrimaryMatch;
  final List<String> detectedBarcodes;
  final String? lastScanRecordId;
  final String detectedObjectName;
  final String suggestedTitle;
  final String diagnosticNote;
}

/// Stored history entry of a Smart Listing or Barcode scan.
class MlScanRecord {
  const MlScanRecord({
    required this.id,
    required this.featureType,
    required this.summary,
    required this.confidence,
    required this.timestampLabel,
    this.tags = const <String>[],
    this.accepted,
    this.correctedCategoryId,
  });

  final String id;
  final String featureType;
  final String summary;
  final double confidence;
  final String timestampLabel;
  final List<String> tags;
  final bool? accepted;
  final String? correctedCategoryId;
}

/// Catalog entry used for ML-03 Barcode Scanning lookup.
class BarcodeCatalogEntry {
  const BarcodeCatalogEntry({
    required this.barcode,
    required this.title,
    required this.categoryId,
    required this.categoryName,
    required this.brand,
    required this.model,
    required this.suggestedPrice,
    required this.description,
    required this.tags,
    this.specs = '',
    this.duplicateActiveCount = 0,
    this.duplicateWarning = false,
  });

  final String barcode;
  final String title;
  final String categoryId;
  final String categoryName;
  final String brand;
  final String model;
  final int suggestedPrice;
  final String description;
  final List<String> tags;
  final String specs;
  final int duplicateActiveCount;
  final bool duplicateWarning;
}

/// Server-computed price percentile statistics from `/api/price-suggestions`.
class PriceSuggestionData {
  const PriceSuggestionData({
    required this.sampleCount,
    required this.hasEnoughSamples,
    required this.minPrice,
    required this.p25Price,
    required this.medianPrice,
    required this.p75Price,
    required this.maxPrice,
    required this.note,
  });

  final int sampleCount;
  final bool hasEnoughSamples;
  final int minPrice;
  final int p25Price;
  final int medianPrice;
  final int p75Price;
  final int maxPrice;
  final String note;
}
