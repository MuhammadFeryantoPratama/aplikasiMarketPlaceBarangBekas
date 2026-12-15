import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/orders_controller.dart';
import '../../models/cart_item.dart';
import '../../routes/app_routes.dart';

/// Shopping cart GetX MVC view (`Keranjang Belanja`) grouped by seller.
class CartPage extends GetView<CartController> {
  const CartPage({super.key});

  void _checkout(BuildContext context) {
    final selectedProducts = controller.checkoutSelected();
    if (selectedProducts.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Pilih minimal satu barang untuk membuat pesanan.'),
          ),
        );
      return;
    }

    final createdOrders =
        Get.find<OrdersController>().createOrders(selectedProducts);
    if (createdOrders.isEmpty) {
      return;
    }

    Get.offNamed<void>(
      AppRoutes.handoverQr,
      arguments: createdOrders.first.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final grouped = controller.groupedBySeller;

      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text(
            'Keranjang Belanja',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          actions: <Widget>[
            if (controller.items.isNotEmpty)
              TextButton(
                onPressed: controller.clearCart,
                child: const Text(
                  'Bersihkan',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        body: controller.items.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.shopping_cart_outlined,
                        size: 56,
                        color: AppColors.textMuted,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Keranjang Belanja Kosong',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Tambahkan barang bekas pilihanmu dari halaman Detail Produk.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : Column(
                children: <Widget>[
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                      children: <Widget>[
                        ...grouped.entries.map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _SellerCartGroupCard(
                              sellerName: entry.key,
                              items: entry.value,
                              isAllSelected:
                                  controller.isSellerAllSelected(entry.key),
                              onToggleSeller: () =>
                                  controller.toggleSeller(entry.key),
                              onToggleItem: controller.toggleItem,
                              onRemoveItem: controller.removeProduct,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.primaryTint,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.15),
                            ),
                          ),
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Semua transaksi COD dapat dinegosiasikan langsung melalui chat sebelum pertemuan serah terima.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textPrimary,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _CartBottomBar(
                    totalPrice: controller.selectedTotalPrice,
                    selectedCount: controller.selectedCount,
                    onCheckout: () => _checkout(context),
                  ),
                ],
              ),
      );
    });
  }
}

class _SellerCartGroupCard extends StatelessWidget {
  const _SellerCartGroupCard({
    required this.sellerName,
    required this.items,
    required this.isAllSelected,
    required this.onToggleSeller,
    required this.onToggleItem,
    required this.onRemoveItem,
  });

  final String sellerName;
  final List<CartItem> items;
  final bool isAllSelected;
  final VoidCallback onToggleSeller;
  final ValueChanged<String> onToggleItem;
  final ValueChanged<String> onRemoveItem;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          InkWell(
            onTap: onToggleSeller,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
              child: Row(
                children: <Widget>[
                  Checkbox(
                    value: isAllSelected,
                    activeColor: AppColors.primary,
                    onChanged: (_) => onToggleSeller(),
                  ),
                  const Icon(
                    Icons.storefront_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      sellerName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          ...items.map((item) {
            final product = item.product;
            return Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 12, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Checkbox(
                    value: item.isSelected,
                    activeColor: AppColors.primary,
                    onChanged: (_) => onToggleItem(product.id),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      product.imageAsset,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 64,
                        height: 64,
                        color: AppColors.subtleSurface,
                        child: const Icon(
                          Icons.image_outlined,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          product.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          product.formattedPrice,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Hapus dari keranjang',
                    onPressed: () => onRemoveItem(product.id),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _CartBottomBar extends StatelessWidget {
  const _CartBottomBar({
    required this.totalPrice,
    required this.selectedCount,
    required this.onCheckout,
  });

  final int totalPrice;
  final int selectedCount;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Total Harga',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatRupiah(totalPrice),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton(
              onPressed: selectedCount == 0 ? null : onCheckout,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
              ),
              child: Text(
                'Buat Pesanan ($selectedCount)',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
