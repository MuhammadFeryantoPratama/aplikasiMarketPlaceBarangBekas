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
  });

  final String id;
  final String featureType;
  final String summary;
  final double confidence;
  final String timestampLabel;
  final List<String> tags;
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
}
