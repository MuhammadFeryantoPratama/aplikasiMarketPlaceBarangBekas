import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Centered Revora brand badge, title, and tagline above the auth card.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.authPrimary,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.storefront_outlined,
            size: 28,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Revora',
          style: TextStyle(
            fontSize: 28,
            height: 34 / 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.25,
            color: AppColors.authPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Jual beli barang bekas layak pakai lebih mudah dan terpercaya.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            height: 21 / 14,
            fontWeight: FontWeight.w400,
            color: AppColors.authOnSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
