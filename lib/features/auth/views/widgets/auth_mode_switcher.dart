import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../view_models/auth_view_model.dart';

/// Pill-shaped segmented switcher toggling between Masuk and Daftar forms.
class AuthModeSwitcher extends StatelessWidget {
  const AuthModeSwitcher({
    super.key,
    required this.selectedMode,
    required this.onModeChanged,
  });

  final AuthMode selectedMode;
  final ValueChanged<AuthMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.authTabTrack,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _ModeTabButton(
              label: 'Masuk',
              isSelected: selectedMode == AuthMode.login,
              onTap: () => onModeChanged(AuthMode.login),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ModeTabButton(
              label: 'Daftar',
              isSelected: selectedMode == AuthMode.register,
              onTap: () => onModeChanged(AuthMode.register),
            ),
          ),
        ],
      ),
    );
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
    return Material(
      color: isSelected ? AppColors.surface : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      elevation: isSelected ? 1 : 0,
      shadowColor: const Color(0x14000000),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              height: 16 / 12,
              letterSpacing: 0.2,
              fontWeight: FontWeight.w600,
              color: isSelected
                  ? AppColors.authPrimary
                  : AppColors.authOnSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
