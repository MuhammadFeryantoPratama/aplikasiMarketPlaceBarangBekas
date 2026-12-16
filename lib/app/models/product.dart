import 'dart:typed_data';

import '../../core/utils/currency_formatter.dart';

/// Lifecycle status of a marketplace listing.
enum ProductStatus {
  active('Aktif'),
  sold('Terjual'),
  deleted('Terhapus');

  const ProductStatus(this.label);

  final String label;
}

/// Model representing a second-hand marketplace listing.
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
    this.brand = '',
    this.model = '',
    this.description = '',
    this.tags = const <String>[],
    this.sellerName = 'Ucup Pratama',
    this.sellerRating = 4.9,
    this.sellerReviewCount = 12,
    this.isCodAvailable = true,
    this.status = ProductStatus.active,
    this.isOwnedByCurrentUser = false,
    this.barcode = '',
    this.flags = const <String>[],
    this.imageBytes,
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
  final String brand;
  final String model;
  final String description;
  final List<String> tags;
  final String sellerName;
  final double sellerRating;
  final int sellerReviewCount;
  final bool isCodAvailable;
  final ProductStatus status;
  final bool isOwnedByCurrentUser;
  final String barcode;
  final List<String> flags;
  final Uint8List? imageBytes;

  String get formattedPrice => formatRupiah(price);

  String get subtitle => '$condition · $location';

  String get brandAndModel {
    final parts = <String>[brand, model]
        .where((part) => part.trim().isNotEmpty)
        .toList();
    return parts.isEmpty ? '-' : parts.join(' ');
  }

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
    String? brand,
    String? model,
    String? description,
    List<String>? tags,
    String? sellerName,
    double? sellerRating,
    int? sellerReviewCount,
    bool? isCodAvailable,
    ProductStatus? status,
    bool? isOwnedByCurrentUser,
    String? barcode,
    List<String>? flags,
    Uint8List? imageBytes,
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
      brand: brand ?? this.brand,
      model: model ?? this.model,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      sellerName: sellerName ?? this.sellerName,
      sellerRating: sellerRating ?? this.sellerRating,
      sellerReviewCount: sellerReviewCount ?? this.sellerReviewCount,
      isCodAvailable: isCodAvailable ?? this.isCodAvailable,
      status: status ?? this.status,
      isOwnedByCurrentUser: isOwnedByCurrentUser ?? this.isOwnedByCurrentUser,
      barcode: barcode ?? this.barcode,
      flags: flags ?? this.flags,
      imageBytes: imageBytes ?? this.imageBytes,
    );
  }
}
