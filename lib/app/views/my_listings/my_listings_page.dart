import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/main_shell_controller.dart';
import '../../controllers/orders_controller.dart';
import '../../models/order_item.dart';
import '../../models/product.dart';
import '../../routes/app_routes.dart';
import '../../widgets/product_image.dart';

enum _MyListingFilter {
  all('Semua'),
  active('Aktif'),
  sold('Terjual'),
  deleted('Terhapus');

  const _MyListingFilter(this.label);

  final String label;
}

/// Seller listings management GetX MVC view (`Barang Saya`).
class MyListingsPage extends StatefulWidget {
  const MyListingsPage({super.key});

  @override
  State<MyListingsPage> createState() => _MyListingsPageState();
}

class _MyListingsPageState extends State<MyListingsPage> {
  _MyListingFilter _filter = _MyListingFilter.all;

  AuthController get _authController => Get.find<AuthController>();
  HomeController get _homeController => Get.find<HomeController>();
  MainShellController get _shellController => Get.find<MainShellController>();
  OrdersController get _ordersController => Get.find<OrdersController>();

  @override
  void initState() {
    super.initState();
    unawaited(_refreshListings());
  }

  Future<void> _refreshListings() async {
    final userId = _authController.currentUser.value?.id;
    await Future.wait<void>(<Future<void>>[
      _homeController.syncFromApi(currentUserId: userId),
      _ordersController.syncFromApi(),
    ]);
  }

  List<Product> _filtered(List<Product> items) {
    return switch (_filter) {
      _MyListingFilter.all => items,
      _MyListingFilter.active =>
        items.where((p) => p.status == ProductStatus.active).toList(),
      _MyListingFilter.sold =>
        items.where((p) => p.status == ProductStatus.sold).toList(),
      _MyListingFilter.deleted =>
        items.where((p) => p.status == ProductStatus.deleted).toList(),
    };
  }

  int _countFor(_MyListingFilter filter, List<Product> items) {
    return switch (filter) {
      _MyListingFilter.all => items.length,
      _MyListingFilter.active =>
        items.where((p) => p.status == ProductStatus.active).length,
      _MyListingFilter.sold =>
        items.where((p) => p.status == ProductStatus.sold).length,
      _MyListingFilter.deleted =>
        items.where((p) => p.status == ProductStatus.deleted).length,
    };
  }

  Future<void> _showEditDialog(Product product) async {
    final titleController = TextEditingController(text: product.title);
    final priceController = TextEditingController(
      text: product.price.toString(),
    );

    final updated = await showDialog<Product>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Barang'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul barang',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga (Rp)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () {
                final title = titleController.text.trim();
                final price =
                    int.tryParse(priceController.text.trim()) ?? product.price;
                if (title.isEmpty || price <= 0) {
                  return;
                }
                Navigator.of(dialogContext).pop(
                  product.copyWith(title: title, price: price),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    titleController.dispose();
    priceController.dispose();

    if (updated != null) {
      _homeController.updateProduct(updated);
    }
  }

  void _goToSellTab() {
    Get.back<void>();
    _shellController.selectTab(2);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final owned = _homeController.myListings;
      final visible = _filtered(owned);

      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text(
            'Barang Saya',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          actions: <Widget>[
            IconButton(
              tooltip: 'Muat ulang',
              onPressed: _refreshListings,
              icon: const Icon(Icons.refresh_rounded),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                onPressed: _goToSellTab,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Jual'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  minimumSize: Size.zero,
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: <Widget>[
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                itemCount: _MyListingFilter.values.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final tab = _MyListingFilter.values[index];
                  final selected = _filter == tab;
                  final count = _countFor(tab, owned);

                  return ChoiceChip(
                    label: Text('${tab.label} ($count)'),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppColors.textPrimary,
                    ),
                    onSelected: (_) => setState(() => _filter = tab),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: visible.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.inventory_2_outlined,
                              size: 52,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Belum ada barang di daftar ini.',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Pasang iklan barang bekasmu sekarang melalui Smart Listing.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                shape: const StadiumBorder(),
                              ),
                              onPressed: _goToSellTab,
                              child: const Text('Jual Barang Sekarang'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: visible.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final product = visible[index];
                        final codOrder =
                            _ordersController.findLatestOrderForProduct(
                          product.id,
                        );
                        return _MyListingCard(
                          product: product,
                          codOrder: codOrder,
                          onCopyCodCode: codOrder == null
                              ? null
                              : () {
                                  Clipboard.setData(
                                    ClipboardData(
                                      text: codOrder.handoverToken,
                                    ),
                                  );
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Kode unik COD berhasil disalin.',
                                        ),
                                      ),
                                    );
                                },
                          onOpenCodHandover: codOrder == null
                              ? null
                              : () => Get.toNamed<void>(
                                    AppRoutes.handoverQr,
                                    arguments: codOrder.id,
                                  ),
                          onEdit: () => _showEditDialog(product),
                          onMarkSold: () => _homeController.updateProductStatus(
                            product.id,
                            ProductStatus.sold,
                          ),
                          onDelete: () => _homeController.updateProductStatus(
                            product.id,
                            ProductStatus.deleted,
                          ),
                          onRestore: () => _homeController.updateProductStatus(
                            product.id,
                            ProductStatus.active,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      );
    });
  }
}

class _MyListingCard extends StatelessWidget {
  const _MyListingCard({
    required this.product,
    required this.codOrder,
    required this.onCopyCodCode,
    required this.onOpenCodHandover,
    required this.onEdit,
    required this.onMarkSold,
    required this.onDelete,
    required this.onRestore,
  });

  final Product product;
  final CodOrder? codOrder;
  final VoidCallback? onCopyCodCode;
  final VoidCallback? onOpenCodHandover;
  final VoidCallback onEdit;
  final VoidCallback onMarkSold;
  final VoidCallback onDelete;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final (Color badgeBg, Color badgeFg) = switch (product.status) {
      ProductStatus.active => (
          const Color(0xFFEAF7EE),
          const Color(0xFF15803D),
        ),
      ProductStatus.sold => (AppColors.primaryTint, AppColors.primary),
      ProductStatus.deleted => (
          const Color(0xFFFEE2E2),
          const Color(0xFFB91C1C),
        ),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ProductImage(
                  source: product.imageAsset,
                  bytes: product.imageBytes,
                  width: 68,
                  height: 68,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        product.status.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: badgeFg,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      product.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${product.formattedPrice} · ${product.subtitle}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (codOrder != null) ...<Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.confirmation_number_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          codOrder!.isCompleted
                              ? 'Kode COD Selesai'
                              : 'Kode Unik COD Pembeli',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          codOrder!.handoverToken,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onCopyCodCode != null)
                    IconButton(
                      tooltip: 'Salin kode unik',
                      onPressed: onCopyCodCode,
                      icon: const Icon(
                        Icons.copy_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ),
                  if (onOpenCodHandover != null)
                    TextButton(
                      onPressed: onOpenCodHandover,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Detail COD',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              if (product.status == ProductStatus.active) ...<Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: onEdit,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.border),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: onMarkSold,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Tandai Terjual'),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'Hapus',
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.textMuted,
                  ),
                ),
              ] else ...<Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: onRestore,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Aktifkan Kembali'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
