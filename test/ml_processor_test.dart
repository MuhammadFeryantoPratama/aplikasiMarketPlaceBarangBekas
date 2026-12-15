import 'package:flutter_test/flutter_test.dart';
import 'package:revora/app/services/ml_result_processor.dart';

void main() {
  group('MlResultProcessor ML-01 (Image Labeling)', () {
    test('maps high-confidence labels to primary accepted category and max 5 tags', () {
      final result = MlResultProcessor.processLabels(const <MlLabelScore>[
        MlLabelScore(label: 'Headphones', confidence: 0.93),
        MlLabelScore(label: 'Audio equipment', confidence: 0.85),
        MlLabelScore(label: 'Electronics', confidence: 0.80),
        MlLabelScore(label: 'Wireless', confidence: 0.72),
        MlLabelScore(label: 'Technology', confidence: 0.65),
        MlLabelScore(label: 'Extra tag', confidence: 0.55),
        MlLabelScore(label: 'Noise', confidence: 0.25),
      ]);

      expect(result.categorySlug, 'elektronik');
      expect(result.categoryName, 'Elektronik');
      expect(result.detectedObjectName, 'Headphone Wireless');
      expect(result.isPrimaryAccepted, isTrue);
      expect(result.isPossibleMatch, isFalse);
      expect(result.tags.length, lessThanOrEqualTo(5));
      expect(result.tags, contains('#elektronik'));
      expect(result.tags, isNot(contains('#noise')));
    });

    test('resolves everyday object names and builds clean suggested titles', () {
      final laptopResult = MlResultProcessor.processLabels(const <MlLabelScore>[
        MlLabelScore(label: 'Laptop', confidence: 0.91),
        MlLabelScore(label: 'Electronics', confidence: 0.84),
      ]);
      expect(laptopResult.detectedObjectName, 'Laptop');
      expect(laptopResult.categorySlug, 'elektronik');
      expect(
        MlResultProcessor.buildSuggestedTitle(
          objectName: laptopResult.detectedObjectName,
          brand: 'Asus',
          model: 'ROG',
        ),
        'Laptop Asus ROG',
      );
    });

    test('marks 0.50-0.70 confidence as possible match needing user confirmation', () {
      final result = MlResultProcessor.processLabels(const <MlLabelScore>[
        MlLabelScore(label: 'Chair', confidence: 0.60),
      ]);

      expect(result.categorySlug, 'furnitur');
      expect(result.isPrimaryAccepted, isFalse);
      expect(result.isPossibleMatch, isTrue);
    });
  });

  group('MlResultProcessor ML-02 (OCR + Contact Moderation)', () {
    test('extracts brand, model, specs and detects phone/url contact leakage', () {
      final result = MlResultProcessor.processOcrText(
        'Sony WH-1000XM4 Wireless ANC USB-C Hubungi WA 0812-3456-7890 @tokobekas',
      );

      expect(result.extractedBrand, 'Sony');
      expect(result.extractedModel, 'WH-1000XM4');
      expect(result.extractedSpecs, contains('Wireless'));
      expect(result.extractedSpecs, contains('ANC'));
      expect(result.hasContactInfo, isTrue);
      expect(result.detectedContacts.length, greaterThanOrEqualTo(2));
    });

    test('reports clean OCR output without contact warning', () {
      final result = MlResultProcessor.processOcrText(
        'Keychron K2 Mechanical Keyboard Bluetooth',
      );

      expect(result.extractedBrand, 'Keychron');
      expect(result.hasContactInfo, isFalse);
      expect(result.detectedContacts, isEmpty);
    });
  });

  group('MlResultProcessor ML-04 (Object Detection Validation)', () {
    test('validates 1-3 objects and flags 0 or >3 objects', () {
      final zero = MlResultProcessor.evaluateObjectDetection(objectCount: 0);
      final one = MlResultProcessor.evaluateObjectDetection(objectCount: 1);
      final many = MlResultProcessor.evaluateObjectDetection(objectCount: 5);

      expect(zero.isValid, isFalse);
      expect(one.isValid, isTrue);
      expect(many.isValid, isFalse);
    });
  });
}
