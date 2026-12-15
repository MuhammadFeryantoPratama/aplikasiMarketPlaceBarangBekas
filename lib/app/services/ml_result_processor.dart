/// Represents one raw label/score pair returned by ML Kit Image Labeling.
class MlLabelScore {
  const MlLabelScore({
    required this.label,
    required this.confidence,
  });

  final String label;
  final double confidence;
}

/// Configurable rule mapping an ML Kit label to a Revora category slug.
class MlLabelMappingRule {
  const MlLabelMappingRule({
    required this.label,
    required this.categorySlug,
    required this.categoryName,
    this.weight = 1.0,
    this.minConfidence = 0.50,
  });

  final String label;
  final String categorySlug;
  final String categoryName;
  final double weight;
  final double minConfidence;
}

/// Processed ML-01 category classification output.
class MlProcessedCategoryResult {
  const MlProcessedCategoryResult({
    required this.categorySlug,
    required this.categoryName,
    required this.confidence,
    required this.isPrimaryAccepted,
    required this.isPossibleMatch,
    required this.tags,
  });

  final String categorySlug;
  final String categoryName;
  final double confidence;
  final bool isPrimaryAccepted;
  final bool isPossibleMatch;
  final List<String> tags;
}

/// Processed ML-02 OCR attribute extraction + moderation check output.
class MlProcessedOcrResult {
  const MlProcessedOcrResult({
    required this.normalizedText,
    required this.extractedBrand,
    required this.extractedModel,
    required this.extractedSpecs,
    required this.detectedContacts,
    required this.hasContactInfo,
  });

  final String normalizedText;
  final String extractedBrand;
  final String extractedModel;
  final String extractedSpecs;
  final List<String> detectedContacts;
  final bool hasContactInfo;
}

/// Processed ML-04 Object Detection listing photo validation output.
class MlObjectValidationResult {
  const MlObjectValidationResult({
    required this.objectCount,
    required this.primaryLabels,
    required this.isValid,
    required this.validationMessage,
  });

  final int objectCount;
  final List<String> primaryLabels;
  final bool isValid;
  final String validationMessage;
}

/// Pure Dart processor that transforms raw Google ML Kit outputs into Revora
/// business actions (weighted category scoring, OCR attribute + contact
/// moderation check, and object count validation).
class MlResultProcessor {
  const MlResultProcessor._();

  static const double labelMinConfidence = 0.50;
  static const double categoryAcceptConfidence = 0.70;
  static const int maxTags = 5;

  static const List<MlLabelMappingRule> defaultRules = <MlLabelMappingRule>[
    MlLabelMappingRule(label: 'headphones', categorySlug: 'elektronik', categoryName: 'Elektronik', weight: 1.0),
    MlLabelMappingRule(label: 'audio equipment', categorySlug: 'elektronik', categoryName: 'Elektronik', weight: 0.9),
    MlLabelMappingRule(label: 'camera', categorySlug: 'elektronik', categoryName: 'Elektronik', weight: 1.0),
    MlLabelMappingRule(label: 'lens', categorySlug: 'elektronik', categoryName: 'Elektronik', weight: 0.85),
    MlLabelMappingRule(label: 'keyboard', categorySlug: 'elektronik', categoryName: 'Elektronik', weight: 1.0),
    MlLabelMappingRule(label: 'laptop', categorySlug: 'elektronik', categoryName: 'Elektronik', weight: 1.0),
    MlLabelMappingRule(label: 'mobile phone', categorySlug: 'elektronik', categoryName: 'Elektronik', weight: 1.0),
    MlLabelMappingRule(label: 'gadget', categorySlug: 'elektronik', categoryName: 'Elektronik', weight: 0.8),
    MlLabelMappingRule(label: 'electronics', categorySlug: 'elektronik', categoryName: 'Elektronik', weight: 0.9),
    MlLabelMappingRule(label: 'bicycle', categorySlug: 'hobi', categoryName: 'Hobi & Olahraga', weight: 1.0),
    MlLabelMappingRule(label: 'sports equipment', categorySlug: 'hobi', categoryName: 'Hobi & Olahraga', weight: 0.9),
    MlLabelMappingRule(label: 'musical instrument', categorySlug: 'hobi', categoryName: 'Hobi & Olahraga', weight: 0.95),
    MlLabelMappingRule(label: 'chair', categorySlug: 'furnitur', categoryName: 'Furnitur', weight: 1.0),
    MlLabelMappingRule(label: 'furniture', categorySlug: 'furnitur', categoryName: 'Furnitur', weight: 0.95),
    MlLabelMappingRule(label: 'table', categorySlug: 'furnitur', categoryName: 'Furnitur', weight: 0.95),
    MlLabelMappingRule(label: 'desk', categorySlug: 'furnitur', categoryName: 'Furnitur', weight: 0.9),
    MlLabelMappingRule(label: 'jacket', categorySlug: 'fashion', categoryName: 'Fashion', weight: 1.0),
    MlLabelMappingRule(label: 'denim', categorySlug: 'fashion', categoryName: 'Fashion', weight: 0.95),
    MlLabelMappingRule(label: 'clothing', categorySlug: 'fashion', categoryName: 'Fashion', weight: 0.9),
    MlLabelMappingRule(label: 'shoe', categorySlug: 'fashion', categoryName: 'Fashion', weight: 0.95),
  ];

  static const List<String> _knownBrands = <String>[
    'Sony',
    'Canon',
    'Fujifilm',
    'Nikon',
    'Keychron',
    'Logitech',
    'Polygon',
    'Brompton',
    'Apple',
    'Samsung',
    'Asus',
    'Lenovo',
    'Ergotec',
    'IKEA',
    'Levis',
    'Uniqlo',
    'Nike',
    'Adidas',
  ];

  /// ML-01: Applies label thresholds (`>= 0.50`), weighted category scoring,
  /// and threshold classification (`>= 0.70` primary, `0.50-0.70` possible).
  static MlProcessedCategoryResult processLabels(
    List<MlLabelScore> rawLabels, {
    List<MlLabelMappingRule>? rules,
  }) {
    final activeRules = rules == null || rules.isEmpty ? defaultRules : rules;
    final filtered = rawLabels
        .where((item) => item.confidence >= labelMinConfidence)
        .toList()
      ..sort((a, b) => b.confidence.compareTo(a.confidence));

    final categoryScores = <String, double>{};
    final categoryWeights = <String, double>{};
    final categoryNames = <String, String>{};

    for (final item in filtered) {
      final normalizedLabel = item.label.trim().toLowerCase();
      for (final rule in activeRules) {
        final ruleLabel = rule.label.trim().toLowerCase();
        if (item.confidence < rule.minConfidence) {
          continue;
        }
        if (normalizedLabel == ruleLabel ||
            normalizedLabel.contains(ruleLabel) ||
            ruleLabel.contains(normalizedLabel)) {
          categoryScores[rule.categorySlug] =
              (categoryScores[rule.categorySlug] ?? 0) +
                  (item.confidence * rule.weight);
          categoryWeights[rule.categorySlug] =
              (categoryWeights[rule.categorySlug] ?? 0) + rule.weight;
          categoryNames[rule.categorySlug] = rule.categoryName;
        }
      }
    }

    String bestSlug = 'elektronik';
    String bestName = 'Elektronik';
    double bestConfidence =
        filtered.isEmpty ? 0.0 : filtered.first.confidence;

    if (categoryScores.isNotEmpty) {
      double highestScore = -1;
      categoryScores.forEach((slug, weightedSum) {
        if (weightedSum > highestScore) {
          highestScore = weightedSum;
          bestSlug = slug;
          bestName = categoryNames[slug] ?? slug;
          final totalWeight = categoryWeights[slug] ?? 1.0;
          bestConfidence = (weightedSum / totalWeight).clamp(0.0, 1.0);
        }
      });
    }

    final tags = <String>[];
    void addTag(String raw) {
      final cleaned = raw
          .trim()
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]'), '');
      if (cleaned.isEmpty) {
        return;
      }
      final formatted = '#$cleaned';
      if (!tags.contains(formatted) && tags.length < maxTags) {
        tags.add(formatted);
      }
    }

    addTag(bestSlug);
    for (final item in filtered) {
      addTag(item.label);
      if (tags.length >= maxTags) {
        break;
      }
    }
    if (tags.isEmpty) {
      tags.add('#revora');
    }

    return MlProcessedCategoryResult(
      categorySlug: bestSlug,
      categoryName: bestName,
      confidence: bestConfidence,
      isPrimaryAccepted: bestConfidence >= categoryAcceptConfidence,
      isPossibleMatch:
          bestConfidence >= labelMinConfidence &&
              bestConfidence < categoryAcceptConfidence,
      tags: tags,
    );
  }

  /// ML-02: Normalizes OCR text, extracts brand/model/specs keywords, and
  /// detects phone numbers, social handles, or URLs (`contact_in_image`).
  static MlProcessedOcrResult processOcrText(String rawText) {
    final normalized =
        rawText.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (normalized.isEmpty) {
      return const MlProcessedOcrResult(
        normalizedText: '',
        extractedBrand: '',
        extractedModel: '',
        extractedSpecs: '',
        detectedContacts: <String>[],
        hasContactInfo: false,
      );
    }

    String brand = '';
    for (final candidate in _knownBrands) {
      if (RegExp('\\b${RegExp.escape(candidate)}\\b', caseSensitive: false)
          .hasMatch(normalized)) {
        brand = candidate;
        break;
      }
    }

    final modelMatch = RegExp(
      r'\b(?:[A-Z]{1,5}[- ]?\d{2,4}[A-Z0-9-]*|[A-Z]{2,5}\d{1,3})\b',
    ).firstMatch(normalized);
    final extractedModel = modelMatch?.group(0)?.trim() ?? '';

    final specMatches = RegExp(
      r'\b(?:\d+(?:-\d+)?\s?(?:mm|MP|GB|TB|Hz|mAh|W|inch)|USB-C|Bluetooth(?:\s?\d\.\d)?|ANC|4K|Wireless)\b',
      caseSensitive: false,
    ).allMatches(normalized);
    final specsList = specMatches
        .map((m) => m.group(0)!.trim())
        .toSet()
        .take(5)
        .toList();

    final contacts = <String>{};
    for (final m in RegExp(r'(?:\+?62|0)8[\d\s\-]{7,13}').allMatches(normalized)) {
      contacts.add(m.group(0)!.trim());
    }
    for (final m
        in RegExp(r'(?:https?:\/\/|www\.|wa\.me\/)\S+', caseSensitive: false)
            .allMatches(normalized)) {
      contacts.add(m.group(0)!.trim());
    }
    for (final m
        in RegExp(r'(?:^|\s)@[a-zA-Z0-9._]{3,}\b').allMatches(normalized)) {
      contacts.add(m.group(0)!.trim());
    }

    final contactList = contacts.toList();
    return MlProcessedOcrResult(
      normalizedText: normalized,
      extractedBrand: brand,
      extractedModel: extractedModel,
      extractedSpecs: specsList.join(', '),
      detectedContacts: contactList,
      hasContactInfo: contactList.isNotEmpty,
    );
  }

  /// ML-04: Validates that 1..3 main objects are visible in the listing photo.
  static MlObjectValidationResult evaluateObjectDetection({
    required int objectCount,
    List<String> primaryLabels = const <String>[],
  }) {
    if (objectCount <= 0) {
      return const MlObjectValidationResult(
        objectCount: 0,
        primaryLabels: <String>[],
        isValid: false,
        validationMessage:
            'Tidak ada objek barang terdeteksi jelas; arahkan kamera lebih dekat ke produk utama.',
      );
    }
    if (objectCount > 3) {
      return MlObjectValidationResult(
        objectCount: objectCount,
        primaryLabels: primaryLabels,
        isValid: false,
        validationMessage:
            'Terdeteksi $objectCount objek; usahakan hanya 1-3 objek agar foto katalog tetap fokus.',
      );
    }
    return MlObjectValidationResult(
      objectCount: objectCount,
      primaryLabels: primaryLabels,
      isValid: true,
      validationMessage:
          'Foto valid: terdeteksi $objectCount objek utama dengan jelas.',
    );
  }
}
