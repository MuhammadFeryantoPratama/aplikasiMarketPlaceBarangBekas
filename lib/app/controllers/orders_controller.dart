import 'dart:async';

import 'package:get/get.dart';

import '../models/order_item.dart';
import '../models/product.dart';
import '../services/revora_api_client.dart';

/// GetX MVC controller managing COD orders and QR handover verification.
class OrdersController extends GetxController {
  OrdersController({
    Product? initialOrderProduct,
    this._apiClient,
  }) {
    if (initialOrderProduct != null) {
      orders.assignAll(<CodOrder>[
        CodOrder(
          id: 'ord-1001',
          product: initialOrderProduct,
          handoverToken: 'REV-COD-8492',
          createdLabel: 'Hari ini · 10:20',
          status: OrderStatus.pendingHandover,
        ),
      ]);
    }
  }

  final RevoraApiClient? _apiClient;
  final RxList<CodOrder> orders = <CodOrder>[].obs;
  final RxMap<String, int> submittedOrderReviews = <String, int>{}.obs;
  final Map<String, String> _idAliases = <String, String>{};

  String _resolveId(String orderId) => _idAliases[orderId] ?? orderId;

  CodOrder? findById(String orderId) {
    final targetId = _resolveId(orderId);
    for (final order in orders) {
      if (order.id == targetId || order.id == orderId) {
        return order;
      }
    }
    return null;
  }

  /// Returns the latest COD order associated with [productId], if any.
  CodOrder? findLatestOrderForProduct(String productId) {
    for (final order in orders) {
      if (order.product.id == productId) {
        return order;
      }
    }
    return null;
  }

  /// Clears in-memory orders and review state when signing out.
  void resetForLogout() {
    orders.clear();
    submittedOrderReviews.clear();
    _idAliases.clear();
  }

  static int? _parseInt(dynamic raw) {
    if (raw is num) {
      return raw.toInt();
    }
    return int.tryParse(raw?.toString() ?? '');
  }

  Future<void> syncFromApi() async {
    final client = _apiClient;
    if (client == null || (client.authToken?.isEmpty ?? true)) {
      return;
    }

    try {
      final response = await client.get('/orders');
      final raw = response['data'];
      if (raw is! List) {
        return;
      }

      final synced = <CodOrder>[];
      for (final row in raw.whereType<Map<String, dynamic>>()) {
        final product = Product(
          id: (row['product_id'] ?? '').toString(),
          title: (row['product_title'] ?? '').toString(),
          price: _parseInt(row['price']) ?? 0,
          condition: 'COD',
          location: (row['product_location'] ?? 'Banjarmasin').toString(),
          categoryId: 'elektronik',
          imageAsset:
              (row['product_image_url'] ?? 'assets/images/headphones.jpg')
                  .toString(),
          sellerName: (row['seller_name'] ?? 'Penjual Revora').toString(),
        );
        synced.add(
          CodOrder(
            id: (row['id'] ?? '').toString(),
            product: product,
            handoverToken: (row['handover_token'] ?? '').toString(),
            createdLabel: (row['created_at'] ?? 'Hari ini').toString(),
            buyerId: _parseInt(row['buyer_id']),
            sellerId: _parseInt(row['seller_id']),
            status: row['status'] == 'completed'
                ? OrderStatus.completed
                : OrderStatus.pendingHandover,
          ),
        );
      }

      orders.assignAll(synced);
    } catch (_) {
      // Keep local orders if offline.
    }
  }

  List<CodOrder> createOrders(List<Product> products) {
    if (products.isEmpty) {
      return const <CodOrder>[];
    }

    final created = <CodOrder>[];
    final now = DateTime.now();

    for (var i = 0; i < products.length; i++) {
      final product = products[i];
      final suffix = ((now.millisecondsSinceEpoch + i * 137) % 9000 + 1000)
          .toString();
      created.add(
        CodOrder(
          id: 'ord-${now.millisecondsSinceEpoch}-$i',
          product: product,
          handoverToken: 'REV-COD-$suffix',
          createdLabel: 'Baru saja',
          status: OrderStatus.pendingHandover,
        ),
      );
    }

    orders.insertAll(0, created);

    final client = _apiClient;
    final numericIds =
        products.map((p) => int.tryParse(p.id)).whereType<int>().toList();
    if (client != null &&
        numericIds.isNotEmpty &&
        (client.authToken?.isNotEmpty ?? false)) {
      unawaited(_createOrdersRemote(client, created, numericIds));
    }

    return created;
  }

  Future<void> _createOrdersRemote(
    RevoraApiClient client,
    List<CodOrder> localOrders,
    List<int> numericProductIds,
  ) async {
    try {
      final response = await client.post(
        '/orders',
        body: <String, dynamic>{'product_ids': numericProductIds},
      );
      final raw = response['data'];
      if (raw is List) {
        for (final row in raw.whereType<Map<String, dynamic>>()) {
          final serverId = (row['id'] ?? '').toString();
          final productId = (row['product_id'] ?? '').toString();
          if (serverId.isEmpty || productId.isEmpty) {
            continue;
          }
          for (final local in localOrders) {
            if (local.product.id == productId) {
              _idAliases[local.id] = serverId;
              break;
            }
          }
        }
      }
      await syncFromApi();
    } catch (_) {
      // Keep local orders if offline.
    }
  }

  bool verifyHandoverToken(String orderId, String inputToken) {
    final resolvedId = _resolveId(orderId);
    final target = findById(resolvedId);
    if (target == null || target.isCompleted) {
      return false;
    }

    final normalized = inputToken.trim().toUpperCase();
    if (normalized != target.handoverToken.toUpperCase()) {
      return false;
    }

    orders.assignAll(
      orders
          .map(
            (order) => order.id == target.id
                ? order.copyWith(status: OrderStatus.completed)
                : order,
          )
          .toList(),
    );

    final numericId = int.tryParse(target.id);
    final client = _apiClient;
    if (numericId != null &&
        client != null &&
        (client.authToken?.isNotEmpty ?? false)) {
      unawaited(
        client
            .post(
              '/orders/$numericId/confirm-handover',
              body: <String, dynamic>{'token': normalized},
            )
            .catchError((_) => <String, dynamic>{}),
      );
    }

    return true;
  }

  Future<bool> submitOrderReview({
    required String orderId,
    required int rating,
    String comment = '',
  }) async {
    final resolvedId = _resolveId(orderId);
    final target = findById(resolvedId);
    if (target == null || !target.isCompleted || rating < 1 || rating > 5) {
      return false;
    }

    submittedOrderReviews[target.id] = rating;
    submittedOrderReviews[orderId] = rating;
    final numericId = int.tryParse(target.id);
    final client = _apiClient;
    if (numericId != null &&
        client != null &&
        (client.authToken?.isNotEmpty ?? false)) {
      try {
        await client.post(
          '/orders/$numericId/review',
          body: <String, dynamic>{
            'rating': rating,
            'comment': comment.trim(),
          },
        );
      } catch (_) {
        // Keep submitted state locally if offline or test environment.
      }
    }
    return true;
  }
}
