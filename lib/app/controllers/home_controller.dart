import 'dart:async';
import 'dart:typed_data';

import 'package:get/get.dart';

import '../../core/constants/app_constants.dart';
import '../models/category_item.dart';
import '../models/product.dart';
import '../models/product_dto.dart';
import '../services/mock_product_service.dart';
import '../services/product_repository.dart';
import '../services/revora_api_client.dart';

/// GetX MVC controller managing marketplace feed, search, categories, wishlist, and listings.
class HomeController extends GetxController {
  HomeController({
    required this._repository,
    this._apiClient,
  });

  final ProductRepository _repository;
  final RevoraApiClient? _apiClient;

  final RxList<CategoryItem> categories = <CategoryItem>[].obs;
  final RxList<Product> _allProducts = <Product>[].obs;
  final RxString selectedCity = AppConstants.defaultCity.obs;
  final RxString selectedCategoryId = MockProductService.allCategoryId.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    categories.assignAll(_repository.getCategories());
    _allProducts.assignAll(_repository.getProducts());
  }

  List<Product> get allProducts => _allProducts
      .where((product) => product.status != ProductStatus.deleted)
      .toList();

  List<Product> get favoriteProducts => _allProducts
      .where(
        (product) =>
            product.isFavorite && product.status != ProductStatus.deleted,
      )
      .toList();

  int get wishlistCount => favoriteProducts.length;

  List<Product> get myListings =>
      _allProducts.where((product) => product.isOwnedByCurrentUser).toList();

  List<Product> get recommendedProducts {
    return _allProducts
        .where(
          (product) =>
              product.status == ProductStatus.active &&
              product.isRecommended &&
              _matchesQuery(product),
        )
        .toList();
  }

  List<Product> get latestProducts {
    return _allProducts.where((product) {
      if (product.status != ProductStatus.active || !product.isLatest) {
        return false;
      }
      final matchesCategory =
          selectedCategoryId.value == MockProductService.allCategoryId ||
              product.categoryId == selectedCategoryId.value;
      return matchesCategory && _matchesQuery(product);
    }).toList();
  }

  Product? findProductById(String productId) {
    for (final item in allProducts) {
      if (item.id == productId) {
        return item;
      }
    }
    return null;
  }

  String categoryLabel(String categoryId) {
    for (final category in categories) {
      if (category.id == categoryId) {
        return category.label;
      }
    }
    return categoryId;
  }

  /// Synchronizes categories, active products, wishlist, and user listings from CI4.
  Future<void> syncFromApi({int? currentUserId}) async {
    final client = _apiClient;
    if (client == null) {
      return;
    }

    try {
      final categoriesRes = await client.get('/categories');
      final rawCategories = categoriesRes['data'];
      if (rawCategories is List) {
        categories.assignAll(<CategoryItem>[
          const CategoryItem(
            id: MockProductService.allCategoryId,
            label: 'Semua',
          ),
          ...rawCategories
              .whereType<Map<String, dynamic>>()
              .map(ProductDto.categoryFromApiJson),
        ]);
      }

      final favoriteIds = <String>{};
      if (client.authToken != null && client.authToken!.isNotEmpty) {
        try {
          final wishRes = await client.get('/wishlist');
          final rawWish = wishRes['data'];
          if (rawWish is List) {
            for (final row in rawWish.whereType<Map<String, dynamic>>()) {
              favoriteIds.add((row['id'] ?? '').toString());
            }
          }
        } catch (_) {
          // Ignore wishlist errors if unauthenticated.
        }
      }

      final productsRes = await client.get('/products');
      final rawProducts = productsRes['data'];
      final synced = <Product>[];
      final seenIds = <String>{};

      if (rawProducts is List) {
        for (final row in rawProducts.whereType<Map<String, dynamic>>()) {
          final product = ProductDto.fromApiJson(
            row,
            currentUserId: currentUserId,
            favoriteProductIds: favoriteIds,
          ).toModel();
          synced.add(product);
          seenIds.add(product.id);
        }
      }

      if (client.authToken != null && client.authToken!.isNotEmpty) {
        try {
          final mineRes = await client.get(
            '/products',
            queryParameters: const <String, String>{'mine': 'true'},
          );
          final rawMine = mineRes['data'];
          if (rawMine is List) {
            for (final row in rawMine.whereType<Map<String, dynamic>>()) {
              final product = ProductDto.fromApiJson(
                row,
                currentUserId: currentUserId,
                favoriteProductIds: favoriteIds,
              ).toModel();
              if (!seenIds.contains(product.id)) {
                synced.add(product);
              }
            }
          }
        } catch (_) {
          // Keep public items if mine query fails.
        }
      }

      final pendingLocalOwned = _allProducts
          .where(
            (product) =>
                product.isOwnedByCurrentUser &&
                product.id.startsWith('prod-') &&
                !seenIds.contains(product.id),
          )
          .toList();

      if (synced.isNotEmpty || pendingLocalOwned.isNotEmpty) {
        _allProducts.assignAll(<Product>[...pendingLocalOwned, ...synced]);
      }
    } catch (_) {
      // Retain local seed data when CI4 server is offline or unreachable.
    }
  }

  bool _matchesQuery(Product product) {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) {
      return true;
    }
    return product.title.toLowerCase().contains(query) ||
        product.location.toLowerCase().contains(query) ||
        product.condition.toLowerCase().contains(query) ||
        product.brand.toLowerCase().contains(query);
  }

  void selectCity(String city) {
    selectedCity.value = city;
  }

  void selectCategory(String categoryId) {
    selectedCategoryId.value = categoryId;
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  void toggleFavorite(String productId) {
    _allProducts.assignAll(
      _allProducts
          .map(
            (product) => product.id == productId
                ? product.copyWith(isFavorite: !product.isFavorite)
                : product,
          )
          .toList(),
    );

    final numericId = int.tryParse(productId);
    final client = _apiClient;
    if (numericId != null &&
        client != null &&
        (client.authToken?.isNotEmpty ?? false)) {
      unawaited(
        client
            .post(
              '/wishlist/toggle',
              body: <String, dynamic>{'product_id': numericId},
            )
            .catchError((_) => <String, dynamic>{}),
      );
    }
  }

  void addProduct(
    Product product, {
    Uint8List? imageBytes,
    String? localImagePath,
    String? scanRecordId,
  }) {
    _allProducts.insert(0, product);

    final client = _apiClient;
    if (client != null && (client.authToken?.isNotEmpty ?? false)) {
      unawaited(
        _createProductRemote(
          client,
          product,
          imageBytes: imageBytes,
          localImagePath: localImagePath,
          scanRecordId: scanRecordId,
        ),
      );
    }
  }

  Future<void> _createProductRemote(
    RevoraApiClient client,
    Product localProduct, {
    Uint8List? imageBytes,
    String? localImagePath,
    String? scanRecordId,
  }) async {
    try {
      final response = await client.post(
        '/products',
        body: <String, dynamic>{
          'title': localProduct.title,
          'price': localProduct.price,
          'condition': localProduct.condition,
          'location': localProduct.location,
          'category_slug': localProduct.categoryId,
          'brand': localProduct.brand,
          'model': localProduct.model,
          'barcode': localProduct.barcode,
          'image_url': localProduct.imageAsset.startsWith('assets/')
              ? localProduct.imageAsset
              : '',
          'description': localProduct.description,
          'tags': localProduct.tags,
          'flags': localProduct.flags,
        },
      );
      final data = response['data'];
      if (data is Map<String, dynamic>) {
        var serverImageUrl = (data['image_url'] ?? localProduct.imageAsset).toString();
        final serverId = (data['id'] ?? '').toString();
        if (serverId.isNotEmpty) {
          if (imageBytes != null ||
              (localImagePath != null && localImagePath.isNotEmpty)) {
            try {
              final uploadRes = await client.uploadMultipart(
                '/products/$serverId/images',
                fieldName: 'image',
                bytes: imageBytes,
                filePath: localImagePath,
                filename: 'listing_$serverId.jpg',
              );
              final uploadedUrl = uploadRes['data']?['image_url']?.toString();
              if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
                serverImageUrl = uploadedUrl;
              }
            } catch (_) {
              // Keep local/default preview path if upload fails.
            }
          }

          if (scanRecordId != null) {
            final numericScanId = int.tryParse(scanRecordId);
            if (numericScanId != null) {
              unawaited(
                client
                    .patch(
                      '/ml/scan-results/$numericScanId',
                      body: <String, dynamic>{
                        'product_id': int.tryParse(serverId),
                      },
                    )
                    .catchError((_) => <String, dynamic>{}),
              );
            }
          }

          var replaced = false;
          final updatedList = _allProducts.map((item) {
            if (item.id == localProduct.id) {
              replaced = true;
              return item.copyWith(
                id: serverId,
                imageAsset: serverImageUrl,
                isOwnedByCurrentUser: true,
              );
            }
            return item;
          }).toList();

          if (!replaced) {
            updatedList.insert(
              0,
              localProduct.copyWith(
                id: serverId,
                imageAsset: serverImageUrl,
                isOwnedByCurrentUser: true,
              ),
            );
          }

          _allProducts.assignAll(updatedList);
        }
      }
    } on ApiServerException catch (e) {
      _allProducts.removeWhere((item) => item.id == localProduct.id);
      if (Get.isSnackbarOpen == false) {
        Get.snackbar(
          'Gagal menyimpan ke database',
          e.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } on ApiConnectionException catch (e) {
      _allProducts.removeWhere((item) => item.id == localProduct.id);
      if (Get.isSnackbarOpen == false) {
        Get.snackbar(
          'Tidak terhubung ke database',
          e.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (_) {
      // Keep local listing on unexpected non-API errors.
    }
  }

  Future<bool> submitProductReport({
    required String productId,
    required String reason,
    String description = '',
  }) async {
    final numericId = int.tryParse(productId);
    final client = _apiClient;
    if (numericId != null &&
        client != null &&
        (client.authToken?.isNotEmpty ?? false)) {
      try {
        await client.post(
          '/reports',
          body: <String, dynamic>{
            'product_id': numericId,
            'reason': reason,
            'description': description,
          },
        );
        return true;
      } catch (_) {
        return false;
      }
    }
    return reason.trim().isNotEmpty;
  }

  void updateProduct(Product updated) {
    _allProducts.assignAll(
      _allProducts
          .map((product) => product.id == updated.id ? updated : product)
          .toList(),
    );

    final numericId = int.tryParse(updated.id);
    final client = _apiClient;
    if (numericId != null &&
        client != null &&
        (client.authToken?.isNotEmpty ?? false)) {
      unawaited(
        client
            .patch(
              '/products/$numericId',
              body: <String, dynamic>{
                'title': updated.title,
                'price': updated.price,
              },
            )
            .catchError((_) => <String, dynamic>{}),
      );
    }
  }

  void updateProductStatus(String productId, ProductStatus status) {
    _allProducts.assignAll(
      _allProducts
          .map(
            (product) => product.id == productId
                ? product.copyWith(status: status)
                : product,
          )
          .toList(),
    );

    final numericId = int.tryParse(productId);
    final client = _apiClient;
    if (numericId != null &&
        client != null &&
        (client.authToken?.isNotEmpty ?? false)) {
      unawaited(
        client
            .patch(
              '/products/$numericId/status',
              body: <String, dynamic>{'status': status.name},
            )
            .catchError((_) => <String, dynamic>{}),
      );
    }
  }
}
