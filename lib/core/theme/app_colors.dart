import 'package:flutter/material.dart';

/// Color palette matching the Revora brand and reference UI.
abstract final class AppColors {
  static const Color primary = Color(0xFF6D0B28);
  static const Color primaryDark = Color(0xFF52071E);
  static const Color primaryTint = Color(0xFFF6ECF0);

  static const Color background = Color(0xFFFAF9F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFEBE4E6);
  static const Color subtleSurface = Color(0xFFF3EFF0);

  static const Color textPrimary = Color(0xFF1A1617);
  static const Color textSecondary = Color(0xFF6E6568);
  static const Color textMuted = Color(0xFF9A9093);

  static const Color shadow = Color(0x0D1A1617);

  // Auth screen palette matching the Revora HTML reference.
  static const Color authPrimary = Color(0xFF780026);
  static const Color authPrimaryHover = Color(0xFF9F1239);
  static const Color authSurface = Color(0xFFFFF8F7);
  static const Color authTabTrack = Color(0xFFFFF0F0);
  static const Color authOnSurface = Color(0xFF251819);
  static const Color authOnSurfaceVariant = Color(0xFF594143);
  static const Color authOutlineVariant = Color(0xFFE0BEC1);
  static const Color authError = Color(0xFFBA1A1A);
}
