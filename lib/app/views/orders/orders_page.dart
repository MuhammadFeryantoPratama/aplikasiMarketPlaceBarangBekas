import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/orders_controller.dart';
import '../../routes/app_routes.dart';
import '../../widgets/product_image.dart';

/// Displays active and completed COD orders with QR handover access.
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  OrdersController get controller => Get.find<OrdersController>();
  AuthController get _authController => Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    unawaited(controller.syncFromApi());
  }

  Future<void> _refresh() => controller.syncFromApi();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final currentUser = _authController.currentUser.value;
      final orders = controller.orders.toList();

      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text(
            'Pesanan & Serah Terima COD',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          actions: <Widget>[
            IconButton(
              tooltip: 'Muat ulang pesanan',
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _refresh,
          child: orders.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const <Widget>[
                    SizedBox(height: 160),
                    Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'Belum ada pesanan pembelian COD aktif. Buat pesanan dari Keranjang Belanja.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    final isDone = order.isCompleted;
                    final isSeller = order.isSellerFor(currentUser);

                    return Material(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        onTap: () => Get.toNamed<void>(
                          AppRoutes.handoverQr,
                          arguments: order.id,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: <Widget>[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: ProductImage(
                                  source: order.product.imageAsset,
                                  bytes: order.product.imageBytes,
                                  width: 62,
                                  height: 62,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: <Widget>[
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isDone
                                                ? const Color(0xFFEAF7EE)
                                                : AppColors.primaryTint,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            order.status.label,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: isDone
                                                  ? const Color(0xFF15803D)
                                                  : AppColors.primary,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isSeller
                                                ? const Color(0xFFEFF6FF)
                                                : AppColors.subtleSurface,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            isSeller
                                                ? 'Penjualan'
                                                : 'Pembelian',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: isSeller
                                                  ? const Color(0xFF1D4ED8)
                                                  : AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      order.product.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isSeller
                                          ? '${order.formattedPrice} · Kode: ${order.handoverToken}'
                                          : '${order.formattedPrice} · ${order.deliveryMethod}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                isSeller
                                    ? Icons.confirmation_number_outlined
                                    : Icons.chevron_right_rounded,
                                color: isSeller
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      );
    });
  }
}
