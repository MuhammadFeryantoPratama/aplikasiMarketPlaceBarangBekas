import 'dart:async';

import 'package:get/get.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../models/product_dto.dart';
import '../services/revora_api_client.dart';

/// GetX MVC controller managing shopping cart items grouped by seller.
class CartController extends GetxController {
  CartController({
    List<Product> initialProducts = const <Product>[],
    this._apiClient,
  }) {
    items.assignAll(
      initialProducts.map((product) => CartItem(product: product)),
    );
  }

  final RevoraApiClient? _apiClient;
  final RxList<CartItem> items = <CartItem>[].obs;

  int get totalCount => items.length;

  List<CartItem> get selectedItems =>
      items.where((item) => item.isSelected).toList();

  int get selectedCount => selectedItems.length;

  int get selectedTotalPrice => selectedItems.fold<int>(
        0,
        (sum, item) => sum + item.product.price,
      );

  bool containsProduct(String productId) =>
      items.any((item) => item.product.id == productId);

  Map<String, List<CartItem>> get groupedBySeller {
    final grouped = <String, List<CartItem>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.product.sellerName, () => <CartItem>[]).add(item);
    }
    return grouped;
  }

  bool isSellerAllSelected(String sellerName) {
    final sellerItems = groupedBySeller[sellerName] ?? const <CartItem>[];
    return sellerItems.isNotEmpty &&
        sellerItems.every((item) => item.isSelected);
  }

  Future<void> syncFromApi() async {
    final client = _apiClient;
    if (client == null || (client.authToken?.isEmpty ?? true)) {
      return;
    }

    try {
      final response = await client.get('/cart');
      final raw = response['data'];
      if (raw is List) {
        items.assignAll(
          raw
              .whereType<Map<String, dynamic>>()
              .map((row) {
                final product = ProductDto.fromApiJson(row).toModel();
                final selected =
                    row['is_selected'] == true || row['is_selected'] == 1;
                return CartItem(product: product, isSelected: selected);
              })
              .toList(),
        );
      }
    } catch (_) {
      // Keep local cart state if offline.
    }
  }

  bool addProduct(Product product) {
    if (product.isOwnedByCurrentUser || containsProduct(product.id)) {
      return false;
    }
    items.insert(0, CartItem(product: product, isSelected: true));

    final numericId = int.tryParse(product.id);
    final client = _apiClient;
    if (numericId != null &&
        client != null &&
        (client.authToken?.isNotEmpty ?? false)) {
      unawaited(
        client
            .post('/cart', body: <String, dynamic>{'product_id': numericId})
            .catchError((_) => <String, dynamic>{}),
      );
    }
    return true;
  }

  void toggleItem(String productId) {
    items.assignAll(
      items
          .map(
            (item) => item.product.id == productId
                ? item.copyWith(isSelected: !item.isSelected)
                : item,
          )
          .toList(),
    );
  }

  void toggleSeller(String sellerName) {
    final nextState = !isSellerAllSelected(sellerName);
    items.assignAll(
      items
          .map(
            (item) => item.product.sellerName == sellerName
                ? item.copyWith(isSelected: nextState)
                : item,
          )
          .toList(),
    );
  }

  void removeProduct(String productId) {
    items.removeWhere((item) => item.product.id == productId);

    final numericId = int.tryParse(productId);
    final client = _apiClient;
    if (numericId != null &&
        client != null &&
        (client.authToken?.isNotEmpty ?? false)) {
      unawaited(
        client
            .delete('/cart/$numericId')
            .catchError((_) => <String, dynamic>{}),
      );
    }
  }

  /// Clears in-memory cart items on logout without calling the API.
  void clearLocal() {
    items.clear();
  }

  void clearCart() {
    if (items.isEmpty) {
      return;
    }
    items.clear();

    final client = _apiClient;
    if (client != null && (client.authToken?.isNotEmpty ?? false)) {
      unawaited(
        client.delete('/cart').catchError((_) => <String, dynamic>{}),
      );
    }
  }

  List<Product> checkoutSelected() {
    final checked = selectedItems.map((item) => item.product).toList();
    if (checked.isEmpty) {
      return const <Product>[];
    }
    items.removeWhere((item) => item.isSelected);
    return checked;
  }
}
