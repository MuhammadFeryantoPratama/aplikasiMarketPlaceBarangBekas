import '../../core/utils/currency_formatter.dart';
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
    this.status = OrderStatus.pendingHandover,
    this.deliveryMethod = 'COD (Ketemu Langsung)',
  });

  final String id;
  final Product product;
  final String handoverToken;
  final String createdLabel;
  final OrderStatus status;
  final String deliveryMethod;

  String get formattedPrice => formatRupiah(product.price);

  bool get isCompleted => status == OrderStatus.completed;

  CodOrder copyWith({
    OrderStatus? status,
  }) {
    return CodOrder(
      id: id,
      product: product,
      handoverToken: handoverToken,
      createdLabel: createdLabel,
      status: status ?? this.status,
      deliveryMethod: deliveryMethod,
    );
  }
}
