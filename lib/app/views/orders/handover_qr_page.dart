import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../controllers/orders_controller.dart';
import '../../models/order_item.dart';
import '../../widgets/product_image.dart';

/// COD handover GetX MVC view (`Serah Terima COD`) using a unique one-time code.
class HandoverQrPage extends StatefulWidget {
  const HandoverQrPage({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  State<HandoverQrPage> createState() => _HandoverQrPageState();
}

class _HandoverQrPageState extends State<HandoverQrPage> {
  final TextEditingController _tokenController = TextEditingController();
  final TextEditingController _reviewCommentController =
      TextEditingController();
  bool _showCodeMode = true;
  int _selectedRating = 5;

  OrdersController get _controller => Get.find<OrdersController>();

  @override
  void dispose() {
    _tokenController.dispose();
    _reviewCommentController.dispose();
    super.dispose();
  }

  void _verifyToken(CodOrder order, [String? overrideToken]) {
    final token = overrideToken ?? _tokenController.text;
    final verified = _controller.verifyHandoverToken(order.id, token);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            verified
                ? 'Serah terima COD berhasil dikonfirmasi! Status pesanan Selesai.'
                : 'Kode unik tidak valid atau pesanan sudah selesai.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final order = _controller.findById(widget.orderId);
      if (order == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Serah Terima COD')),
          body: const Center(child: Text('Pesanan tidak ditemukan.')),
        );
      }

      final isDone = order.isCompleted;

      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text(
            'Serah Terima COD',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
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
                        width: 60,
                        height: 60,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            order.product.title,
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
                            order.formattedPrice,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            order.status.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDone
                                  ? const Color(0xFF15803D)
                                  : AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.subtleSurface,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: _ModeTabButton(
                        label: 'Kode Unik',
                        isSelected: _showCodeMode,
                        onTap: () => setState(() => _showCodeMode = true),
                      ),
                    ),
                    Expanded(
                      child: _ModeTabButton(
                        label: 'Konfirmasi Pembeli',
                        isSelected: !_showCodeMode,
                        onTap: () => setState(() => _showCodeMode = false),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (_showCodeMode)
                _UniqueCodeDisplayCard(
                  order: order,
                  onCopyToken: () {
                    Clipboard.setData(
                      ClipboardData(text: order.handoverToken),
                    );
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('Kode unik serah terima disalin.'),
                        ),
                      );
                  },
                )
              else
                _CodeVerifyCard(
                  order: order,
                  controller: _tokenController,
                  onVerify: () => _verifyToken(order),
                  onQuickConfirm: () =>
                      _verifyToken(order, order.handoverToken),
                ),
              if (order.isCompleted) ...<Widget>[
                const SizedBox(height: 16),
                _SellerReviewCard(
                  order: order,
                  submittedRating:
                      _controller.submittedOrderReviews[order.id],
                  selectedRating: _selectedRating,
                  commentController: _reviewCommentController,
                  onSelectRating: (r) => setState(() => _selectedRating = r),
                  onSubmit: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final ok = await _controller.submitOrderReview(
                      orderId: order.id,
                      rating: _selectedRating,
                      comment: _reviewCommentController.text,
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
                                ? 'Terima kasih! Ulasan $_selectedRating bintang tersimpan.'
                                : 'Gagal mengirim ulasan.',
                          ),
                        ),
                      );
                  },
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}

class _ModeTabButton extends StatelessWidget {
  const _ModeTabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? const <BoxShadow>[
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _UniqueCodeDisplayCard extends StatelessWidget {
  const _UniqueCodeDisplayCard({
    required this.order,
    required this.onCopyToken,
  });

  final CodOrder order;
  final VoidCallback onCopyToken;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          Icon(
            order.isCompleted
                ? Icons.verified_rounded
                : Icons.confirmation_number_outlined,
            size: 42,
            color: order.isCompleted
                ? const Color(0xFF15803D)
                : AppColors.primary,
          ),
          const SizedBox(height: 10),
          Text(
            order.isCompleted
                ? 'Serah Terima Selesai'
                : 'Kode Unik Serah Terima COD',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tunjukkan atau sebutkan kode unik ini saat pembayaran dan pengecekan barang COD.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          InkWell(
            onTap: onCopyToken,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SelectableText(
                        order.handoverToken,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.copy_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Ketuk kode untuk menyalin · Berlaku 24 jam · Sekali pakai',
            style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _CodeVerifyCard extends StatelessWidget {
  const _CodeVerifyCard({
    required this.order,
    required this.controller,
    required this.onVerify,
    required this.onQuickConfirm,
  });

  final CodOrder order;
  final TextEditingController controller;
  final VoidCallback onVerify;
  final VoidCallback onQuickConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'Konfirmasi Serah Terima COD',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            order.isCompleted
                ? 'Transaksi ini sudah dikonfirmasi selesai.'
                : 'Masukkan kode unik serah terima dari penjual (${order.handoverToken}) untuk menyelesaikan transaksi.',
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey<String>('handover-token-field'),
            controller: controller,
            enabled: !order.isCompleted,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: 'Kode Unik Serah Terima',
              hintText: order.handoverToken,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: order.isCompleted ? null : onVerify,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
            child: const Text('Verifikasi Kode Unik'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: order.isCompleted ? null : onQuickConfirm,
            icon: const Icon(Icons.verified_outlined, size: 18),
            label: const Text('Konfirmasi Cepat Kode Unik'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _SellerReviewCard extends StatelessWidget {
  const _SellerReviewCard({
    required this.order,
    required this.submittedRating,
    required this.selectedRating,
    required this.commentController,
    required this.onSelectRating,
    required this.onSubmit,
  });

  final CodOrder order;
  final int? submittedRating;
  final int selectedRating;
  final TextEditingController commentController;
  final ValueChanged<int> onSelectRating;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final alreadyReviewed = submittedRating != null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            alreadyReviewed
                ? 'Ulasan Penjual Terkirim'
                : 'Beri Ulasan untuk ${order.product.sellerName}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          if (alreadyReviewed)
            Text(
              'Anda memberikan rating $submittedRating/5 untuk transaksi COD ini.',
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF15803D),
                fontWeight: FontWeight.w600,
              ),
            )
          else ...<Widget>[
            const Text(
              'Bantu pembeli lain menilai kejujuran dan kecepatan COD penjual.',
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List<Widget>.generate(5, (index) {
                final star = index + 1;
                final active = star <= selectedRating;
                return IconButton(
                  key: ValueKey<String>('review-star-$star'),
                  onPressed: () => onSelectRating(star),
                  icon: Icon(
                    active ? Icons.star_rounded : Icons.star_border_rounded,
                    color: const Color(0xFFF59E0B),
                    size: 32,
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey<String>('review-comment-field'),
              controller: commentController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Ulasan singkat (opsional)',
                hintText: 'Contoh: Kondisi barang sesuai foto, COD tepat waktu.',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const ValueKey<String>('submit-review-button'),
              onPressed: onSubmit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
              child: const Text('Kirim Ulasan'),
            ),
          ],
        ],
      ),
    );
  }
}
