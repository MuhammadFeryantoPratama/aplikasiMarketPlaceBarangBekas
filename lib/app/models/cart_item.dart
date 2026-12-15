import 'product.dart';

/// Represents a product entry inside the buyer's shopping cart.
class CartItem {
  const CartItem({
    required this.product,
    this.isSelected = true,
  });

  final Product product;
  final bool isSelected;

  CartItem copyWith({
    Product? product,
    bool? isSelected,
  }) {
    return CartItem(
      product: product ?? this.product,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
