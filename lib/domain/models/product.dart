import '../../core/utils/currency_formatter.dart';

/// Clean domain model representing a second-hand marketplace listing.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.condition,
    required this.location,
    required this.categoryId,
    required this.imageAsset,
    this.isRecommended = false,
    this.isLatest = true,
    this.isFavorite = false,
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
  final bool isFavorite;

  String get formattedPrice => formatRupiah(price);

  String get subtitle => '$condition · $location';

  Product copyWith({
    String? id,
    String? title,
    int? price,
    String? condition,
    String? location,
    String? categoryId,
    String? imageAsset,
    bool? isRecommended,
    bool? isLatest,
    bool? isFavorite,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      price: price ?? this.price,
      condition: condition ?? this.condition,
      location: location ?? this.location,
      categoryId: categoryId ?? this.categoryId,
      imageAsset: imageAsset ?? this.imageAsset,
      isRecommended: isRecommended ?? this.isRecommended,
      isLatest: isLatest ?? this.isLatest,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
