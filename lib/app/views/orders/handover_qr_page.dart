import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../controllers/ml_scan_controller.dart';
import '../../controllers/orders_controller.dart';
import '../../models/order_item.dart';
import '../../widgets/product_image.dart';

/// COD handover GetX MVC view (`Serah Terima COD`) with QR display & verification.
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
  bool _showQrMode = true;
  int _selectedRating = 5;

  OrdersController get _controller => Get.find<OrdersController>();
  MlScanController? get _mlController =>
      Get.isRegistered<MlScanController>() ? Get.find<MlScanController>() : null;

  @override
  void dispose() {
    _tokenController.dispose();
    _reviewCommentController.dispose();
    super.dispose();
  }

  Future<void> _scanQrWithMlKit(CodOrder order) async {
    final ml = _mlController;
    if (ml == null) {
      return;
    }
    final scannedToken = await ml.pickAndScanQrToken(fromCamera: true);
    if (!mounted) {
      return;
    }
    if (scannedToken == null || scannedToken.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'QR tidak terbaca otomatis. Gunakan kamera Android atau input manual.',
            ),
          ),
        );
      return;
    }
    _tokenController.text = scannedToken;
    _verifyToken(order, scannedToken);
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
                : 'Token QR tidak valid atau pesanan sudah selesai.',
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
                        label: 'Tampilkan QR',
                        isSelected: _showQrMode,
                        onTap: () => setState(() => _showQrMode = true),
                      ),
                    ),
                    Expanded(
                      child: _ModeTabButton(
                        label: 'Scan QR Pembeli',
                        isSelected: !_showQrMode,
                        onTap: () => setState(() => _showQrMode = false),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (_showQrMode)
                _QrDisplayCard(
                  order: order,
                  onCopyToken: () {
                    Clipboard.setData(
                      ClipboardData(text: order.handoverToken),
                    );
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('Token serah terima disalin.'),
                        ),
                      );
                  },
                )
              else
                _QrVerifyCard(
                  order: order,
                  controller: _tokenController,
                  onVerify: () => _verifyToken(order),
                  onScanMlKit: () => _scanQrWithMlKit(order),
                  onSimulateScan: () =>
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

class _QrDisplayCard extends StatelessWidget {
  const _QrDisplayCard({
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
          Text(
            order.isCompleted
                ? 'Serah Terima Selesai'
                : 'Tunjukkan QR ke Pembeli',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pembeli memindai QR ini saat barang sudah dicek dan diserahterimakan.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: CustomPaint(
              size: const Size(176, 176),
              painter: _QrMatrixPainter(seedText: order.handoverToken),
            ),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: onCopyToken,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    order.handoverToken,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.copy_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Berlaku 24 jam · Sekali pakai',
            style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _QrVerifyCard extends StatelessWidget {
  const _QrVerifyCard({
    required this.order,
    required this.controller,
    required this.onVerify,
    required this.onScanMlKit,
    required this.onSimulateScan,
  });

  final CodOrder order;
  final TextEditingController controller;
  final VoidCallback onVerify;
  final VoidCallback onScanMlKit;
  final VoidCallback onSimulateScan;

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
                : 'Masukkan kode token serah terima dari penjual (${order.handoverToken}) atau simulasi scan QR.',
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
              labelText: 'Token Serah Terima',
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
            child: const Text('Verifikasi Token Manual'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: order.isCompleted ? null : onScanMlKit,
            icon: const Icon(Icons.camera_alt_outlined, size: 18),
            label: const Text('Pindai QR Kamera (ML Kit)'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: order.isCompleted ? null : onSimulateScan,
            icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
            label: const Text('Simulasi Scan QR Berhasil'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: const BorderSide(color: AppColors.border),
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

/// Deterministic QR-style matrix painter so handover QR renders crisply offline.
class _QrMatrixPainter extends CustomPainter {
  const _QrMatrixPainter({required this.seedText});

  final String seedText;

  static const int _gridSize = 21;

  bool _isFinder(int r, int c) {
    final topLeft = r < 7 && c < 7;
    final topRight = r < 7 && c >= _gridSize - 7;
    final bottomLeft = r >= _gridSize - 7 && c < 7;
    return topLeft || topRight || bottomLeft;
  }

  bool _finderFilled(int r, int c) {
    final lr = r >= _gridSize - 7 ? r - (_gridSize - 7) : r;
    final lc = c >= _gridSize - 7 ? c - (_gridSize - 7) : c;
    if (lr == 0 || lr == 6 || lc == 0 || lc == 6) {
      return true;
    }
    if (lr >= 2 && lr <= 4 && lc >= 2 && lc <= 4) {
      return true;
    }
    return false;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.textPrimary;
    final cell = size.width / _gridSize;
    final hashBase = seedText.codeUnits.fold<int>(17, (acc, v) => acc * 31 + v);

    for (var r = 0; r < _gridSize; r++) {
      for (var c = 0; c < _gridSize; c++) {
        final filled = _isFinder(r, c)
            ? _finderFilled(r, c)
            : ((hashBase + r * 19 + c * 37 + (r ^ c) * 7) % 5) < 2;

        if (filled) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell, cell),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrMatrixPainter oldDelegate) =>
      oldDelegate.seedText != seedText;
}
