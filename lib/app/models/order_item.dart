import '../../core/utils/currency_formatter.dart';
import 'auth_user.dart';
import 'product.dart';

/// Status of a COD transaction order.
enum OrderStatus {
  pendingHandover('Menunggu Serah Terima'),
  completed('Selesai');

  const OrderStatus(this.label);

  final String label;
}

/// Represents a COD marketplace order with an associated QR handover token.
class CodOrder {
  const CodOrder({
    required this.id,
    required this.product,
    required this.handoverToken,
    required this.createdLabel,
    this.buyerId,
    this.sellerId,
    this.status = OrderStatus.pendingHandover,
    this.deliveryMethod = 'COD (Ketemu Langsung)',
  });

  final String id;
  final Product product;
  final String handoverToken;
  final String createdLabel;
  final int? buyerId;
  final int? sellerId;
  final OrderStatus status;
  final String deliveryMethod;

  String get formattedPrice => formatRupiah(product.price);

  bool get isCompleted => status == OrderStatus.completed;

  /// Returns true only when [user] is the seller of this order.
  bool isSellerFor(AuthUser? user) {
    final userId = user?.id;
    if (userId == null || sellerId == null) {
      return false;
    }
    return sellerId == userId;
  }

  CodOrder copyWith({
    OrderStatus? status,
  }) {
    return CodOrder(
      id: id,
      product: product,
      handoverToken: handoverToken,
      createdLabel: createdLabel,
      buyerId: buyerId,
      sellerId: sellerId,
      status: status ?? this.status,
      deliveryMethod: deliveryMethod,
    );
  }
}
