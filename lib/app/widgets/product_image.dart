import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../services/api_config.dart';

/// Unified image renderer for bundled assets, server uploads, and in-memory
/// camera/gallery picks (Web & Android safe).
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.source,
    this.bytes,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String source;
  final Uint8List? bytes;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    Widget fallback() => Container(
          width: width,
          height: height,
          color: AppColors.subtleSurface,
          alignment: Alignment.center,
          child: const Icon(
            Icons.image_outlined,
            color: AppColors.textSecondary,
          ),
        );

    final mem = bytes;
    if (mem != null && mem.isNotEmpty) {
      return Image.memory(
        mem,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => fallback(),
      );
    }

    final trimmed = source.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Image.network(
        trimmed,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => fallback(),
      );
    }

    if (trimmed.startsWith('uploads/')) {
      return Image.network(
        '${ApiConfig.originUrl}/$trimmed',
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => fallback(),
      );
    }

    if (trimmed.startsWith('assets/')) {
      return Image.asset(
        trimmed,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => fallback(),
      );
    }

    return fallback();
  }
}
