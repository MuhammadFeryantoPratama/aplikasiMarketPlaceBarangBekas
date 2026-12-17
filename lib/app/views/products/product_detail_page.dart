import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/chat_controller.dart';
import '../../controllers/home_controller.dart';
import '../../models/product.dart';
import '../../routes/app_routes.dart';
import '../../widgets/product_image.dart';

/// Product detail GetX MVC view (`Detail Produk`).
class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({
    super.key,
    required this.productId,
  });

  final String productId;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int _photoIndex = 0;

  HomeController get _homeController => Get.find<HomeController>();
  CartController get _cartController => Get.find<CartController>();
  ChatController get _chatController => Get.find<ChatController>();

  void _openCart() {
    Get.toNamed<void>(AppRoutes.cart);
  }

  void _openChat(Product product) {
    final conversation = _chatController.openOrCreateConversation(product);
    Get.toNamed<void>(AppRoutes.chatDetail, arguments: conversation.id);
  }

  void _addToCart(Product product) {
    if (product.isOwnedByCurrentUser) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Anda tidak dapat membeli barang yang Anda jual sendiri.'),
          ),
        );
      return;
    }
    final added = _cartController.addProduct(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? '${product.title} ditambahkan ke keranjang.'
                : '${product.title} sudah ada di keranjang.',
          ),
          action: SnackBarAction(
            label: 'Keranjang',
            onPressed: _openCart,
          ),
        ),
      );
  }

  Future<void> _showReportDialog(Product product) async {
    final messenger = ScaffoldMessenger.of(context);
    final submission = await showDialog<_ReportSubmission>(
      context: context,
      builder: (_) => _ReportListingDialog(productTitle: product.title),
    );
    if (submission == null) {
      return;
    }

    final ok = await _homeController.submitProductReport(
      productId: product.id,
      reason: submission.reason,
      description: submission.description,
    );
    if (!mounted) {
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'Laporan berhasil dikirim untuk ditinjau moderator.'
                : 'Gagal mengirim laporan. Coba lagi nanti.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final product = _homeController.findProductById(widget.productId);
      if (product == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Detail Produk')),
          body: const Center(
            child: Text('Produk tidak ditemukan atau telah dihapus.'),
          ),
        );
      }

      final gallery = <String>[
        product.imageAsset,
        product.imageAsset,
        product.imageAsset,
      ];

      return Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _DetailImageHeader(
                      images: gallery,
                      imageBytes: product.imageBytes,
                      currentIndex: _photoIndex,
                      isFavorite: product.isFavorite,
                      cartCount: _cartController.totalCount,
                      onPageChanged: (index) =>
                          setState(() => _photoIndex = index),
                      onBack: () => Get.back<void>(),
                      onToggleFavorite: () =>
                          _homeController.toggleFavorite(product.id),
                      onOpenCart: _openCart,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: <Widget>[
                              _InfoBadge(
                                label: product.condition,
                                backgroundColor: AppColors.primaryTint,
                                textColor: AppColors.primary,
                              ),
                              if (product.isCodAvailable)
                                const _InfoBadge(
                                  label: 'COD Tersedia',
                                  backgroundColor: Color(0xFFEAF7EE),
                                  textColor: Color(0xFF15803D),
                                  icon: Icons.verified_outlined,
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            product.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            product.formattedPrice,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  '${product.location} · Dipasang hari ini',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: _SpecCard(
                                  label: 'Kategori',
                                  value: _homeController
                                      .categoryLabel(product.categoryId),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _SpecCard(
                                  label: 'Merek & Model',
                                  value: product.brandAndModel,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Deskripsi Barang',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            product.description.isEmpty
                                ? 'Barang bekas layak pakai dalam kondisi baik dan siap dicek saat serah terima COD.'
                                : product.description,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textSecondary,
                              height: 1.5,
                            ),
                          ),
                          if (product.tags.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: product.tags
                                  .map(
                                    (tag) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.subtleSurface,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        tag,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                          const SizedBox(height: 18),
                          _SellerInfoCard(
                            sellerName: product.sellerName,
                            location: product.location,
                            rating: product.sellerRating,
                            reviewCount: product.sellerReviewCount,
                            isOwnProduct: product.isOwnedByCurrentUser,
                            onChatTap: () => _openChat(product),
                          ),
                          const SizedBox(height: 12),
                          if (product.flags.contains('contact_in_image'))
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: const Color(0xFFFED7AA)),
                              ),
                              child: const Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.warning_amber_rounded,
                                    size: 18,
                                    color: Color(0xFFC2410C),
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Peringatan moderasi ML: foto listing terindikasi memuat kontak pribadi.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF9A3412),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              key: const ValueKey<String>(
                                  'report-listing-button'),
                              onPressed: () => _showReportDialog(product),
                              icon: const Icon(
                                Icons.flag_outlined,
                                size: 17,
                                color: AppColors.textSecondary,
                              ),
                              label: const Text(
                                'Laporkan Barang',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _DetailBottomBar(
              isOwnProduct: product.isOwnedByCurrentUser,
              inCart: _cartController.containsProduct(product.id),
              onChatTap: () => _openChat(product),
              onAddCartTap: () => _addToCart(product),
              onManageListingTap: () => Get.toNamed<void>(AppRoutes.myListings),
            ),
          ],
        ),
      );
    });
  }
}

class _DetailImageHeader extends StatelessWidget {
  const _DetailImageHeader({
    required this.images,
    required this.imageBytes,
    required this.currentIndex,
    required this.isFavorite,
    required this.cartCount,
    required this.onPageChanged,
    required this.onBack,
    required this.onToggleFavorite,
    required this.onOpenCart,
  });

  final List<String> images;
  final Uint8List? imageBytes;
  final int currentIndex;
  final bool isFavorite;
  final int cartCount;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onBack;
  final VoidCallback onToggleFavorite;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: Stack(
        children: <Widget>[
          PageView.builder(
            itemCount: images.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) {
              return ProductImage(
                source: images[index],
                bytes: imageBytes,
                width: double.infinity,
                height: 300,
              );
            },
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Row(
                children: <Widget>[
                  _CircleOverlayButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: onBack,
                  ),
                  const Spacer(),
                  _CircleOverlayButton(
                    icon: isFavorite ? Icons.favorite : Icons.favorite_border,
                    iconColor:
                        isFavorite ? AppColors.primary : AppColors.textPrimary,
                    onTap: onToggleFavorite,
                  ),
                  const SizedBox(width: 8),
                  Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      _CircleOverlayButton(
                        icon: Icons.shopping_cart_outlined,
                        onTap: onOpenCart,
                      ),
                      if (cartCount > 0)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$cartCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 14,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '${currentIndex + 1} / ${images.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleOverlayButton extends StatelessWidget {
  const _CircleOverlayButton({
    required this.icon,
    required this.onTap,
    this.iconColor = AppColors.textPrimary,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 1,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 20, color: iconColor),
        ),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 13.5, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecCard extends StatelessWidget {
  const _SpecCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SellerInfoCard extends StatelessWidget {
  const _SellerInfoCard({
    required this.sellerName,
    required this.location,
    required this.rating,
    required this.reviewCount,
    required this.isOwnProduct,
    required this.onChatTap,
  });

  final String sellerName;
  final String location;
  final double rating;
  final int reviewCount;
  final bool isOwnProduct;
  final VoidCallback onChatTap;

  @override
  Widget build(BuildContext context) {
    final initial = sellerName.isEmpty ? 'R' : sellerName[0].toUpperCase();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primaryTint,
            child: Text(
              initial,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  sellerName,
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
                  '★ ${rating.toStringAsFixed(1)} ($reviewCount ulasan) · $location',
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
          if (!isOwnProduct) ...<Widget>[
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: onChatTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.border),
                shape: const StadiumBorder(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              child: const Text('Chat', style: TextStyle(fontSize: 12.5)),
            ),
          ] else ...<Widget>[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Barang Anda',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailBottomBar extends StatelessWidget {
  const _DetailBottomBar({
    required this.isOwnProduct,
    required this.inCart,
    required this.onChatTap,
    required this.onAddCartTap,
    required this.onManageListingTap,
  });

  final bool isOwnProduct;
  final bool inCart;
  final VoidCallback onChatTap;
  final VoidCallback onAddCartTap;
  final VoidCallback onManageListingTap;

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
        child: isOwnProduct
            ? SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onManageListingTap,
                  icon: const Icon(Icons.inventory_2_outlined, size: 18),
                  label: const Text('Kelola di Barang Saya'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 13,
                    ),
                  ),
                ),
              )
            : Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onChatTap,
                      icon: const Icon(Icons.chat_bubble_outline_rounded,
                          size: 18),
                      label: const Text('Chat Penjual'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onAddCartTap,
                      icon: Icon(
                        inCart
                            ? Icons.check_rounded
                            : Icons.add_shopping_cart_rounded,
                        size: 18,
                      ),
                      label: Text(inCart ? 'Di Keranjang' : '+ Keranjang'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _ReportSubmission {
  const _ReportSubmission({
    required this.reason,
    required this.description,
  });

  final String reason;
  final String description;
}

class _ReportListingDialog extends StatefulWidget {
  const _ReportListingDialog({required this.productTitle});

  final String productTitle;

  @override
  State<_ReportListingDialog> createState() => _ReportListingDialogState();
}

class _ReportListingDialogState extends State<_ReportListingDialog> {
  static const List<String> _reasons = <String>[
    'Foto mengandung nomor kontak pribadi',
    'Barang tidak sesuai / indikasi penipuan',
    'Harga tidak wajar atau spam',
    'Barang terlarang',
  ];

  final TextEditingController _descController = TextEditingController();
  String _selectedReason = _reasons.first;

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Laporkan Barang'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Laporkan "${widget.productTitle}" jika melanggar ketentuan Revora.',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _selectedReason,
              decoration: const InputDecoration(
                labelText: 'Alasan laporan',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: _reasons
                  .map(
                    (r) => DropdownMenuItem<String>(
                      value: r,
                      child: Text(r, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedReason = value);
                }
              },
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey<String>('report-description-field'),
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Detail tambahan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          onPressed: () => Navigator.of(context).pop(
            _ReportSubmission(
              reason: _selectedReason,
              description: _descController.text.trim(),
            ),
          ),
          child: const Text('Kirim Laporan'),
        ),
      ],
    );
  }
}
