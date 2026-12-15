import 'dart:convert';

import 'category_item.dart';
import 'product.dart';

/// Data transfer object mapping CI4 REST API payloads into MVC models.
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
    this.brand = '',
    this.model = '',
    this.description = '',
    this.tags = const <String>[],
    this.sellerName = 'Ucup Pratama',
    this.sellerRating = 4.9,
    this.sellerReviewCount = 12,
    this.isCodAvailable = true,
    this.isOwnedByCurrentUser = false,
    this.barcode = '',
    this.status = ProductStatus.active,
    this.isFavorite = false,
    this.flags = const <String>[],
  });

  factory ProductDto.fromApiJson(
    Map<String, dynamic> json, {
    int? currentUserId,
    Set<String> favoriteProductIds = const <String>{},
  }) {
    final idStr = (json['id'] ?? '').toString();
    final parsedTags = _parseStringList(json['tags']);

    final statusStr = (json['status'] ?? 'active').toString();
    final status = switch (statusStr) {
      'sold' => ProductStatus.sold,
      'deleted' => ProductStatus.deleted,
      _ => ProductStatus.active,
    };

    final ownerId = (json['user_id'] as num?)?.toInt();

    return ProductDto(
      id: idStr,
      title: (json['title'] ?? '').toString(),
      price: (json['price'] as num?)?.toInt() ?? 0,
      condition: (json['condition'] ?? 'Good').toString(),
      location: (json['location'] ?? 'Banjarmasin').toString(),
      categoryId: (json['category_slug'] ?? json['category_id'] ?? 'elektronik')
          .toString(),
      imageAsset:
          (json['image_url'] ?? 'assets/images/headphones.jpg').toString(),
      isRecommended:
          json['is_recommended'] == true || json['is_recommended'] == 1,
      isLatest: json['is_latest'] == true || json['is_latest'] == 1,
      brand: (json['brand'] ?? '').toString(),
      model: (json['model'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      tags: parsedTags,
      sellerName: (json['seller_name'] ?? 'Penjual Revora').toString(),
      sellerRating: (json['seller_rating'] as num?)?.toDouble() ?? 4.9,
      sellerReviewCount:
          (json['seller_review_count'] as num?)?.toInt() ?? 0,
      isOwnedByCurrentUser: currentUserId != null && ownerId == currentUserId,
      barcode: (json['barcode'] ?? '').toString(),
      status: status,
      isFavorite: favoriteProductIds.contains(idStr),
      flags: _parseStringList(json['flags']),
    );
  }

  static List<String> _parseStringList(dynamic raw) {
    if (raw is List) {
      return raw.map((e) => e.toString()).toList();
    }
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          return decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {
        return const <String>[];
      }
    }
    return const <String>[];
  }

  static CategoryItem categoryFromApiJson(Map<String, dynamic> json) {
    return CategoryItem(
      id: (json['slug'] ?? json['id'] ?? '').toString(),
      label: (json['name'] ?? '').toString(),
    );
  }

  final String id;
  final String title;
  final int price;
  final String condition;
  final String location;
  final String categoryId;
  final String imageAsset;
  final bool isRecommended;
  final bool isLatest;
  final String brand;
  final String model;
  final String description;
  final List<String> tags;
  final String sellerName;
  final double sellerRating;
  final int sellerReviewCount;
  final bool isCodAvailable;
  final bool isOwnedByCurrentUser;
  final String barcode;
  final ProductStatus status;
  final bool isFavorite;
  final List<String> flags;

  Product toModel() {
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
      isFavorite: isFavorite,
      brand: brand,
      model: model,
      description: description,
      tags: tags,
      sellerName: sellerName,
      sellerRating: sellerRating,
      sellerReviewCount: sellerReviewCount,
      isCodAvailable: isCodAvailable,
      status: status,
      isOwnedByCurrentUser: isOwnedByCurrentUser,
      barcode: barcode,
      flags: flags,
    );
  }
}
