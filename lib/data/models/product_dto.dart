import '../../domain/models/product.dart';

/// Data transfer object matching the planned REST API product schema (PRD 7.1).
class ProductDto {
  const ProductDto({
    required this.id,
    required this.title,
    required this.price,
    required this.condition,
    required this.location,
    required this.categoryId,
    required this.imageAsset,
    this.isRecommended = false,
    this.isLatest = true,
  });

  final String id;
  final String title;
  final int price;
  final String condition;
  final String location;
  final String categoryId;
  final String imageAsset;
  final bool isRecommended;
  final bool isLatest;

  Product toDomain() {
    return Product(
      id: id,
      title: title,
      price: price,
      condition: condition,
      location: location,
      categoryId: categoryId,
      imageAsset: imageAsset,
      isRecommended: isRecommended,
      isLatest: isLatest,
    );
  }
}
