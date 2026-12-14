import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/models/product.dart';
import '../../auth/view_models/auth_view_model.dart';
import 'widgets/profile_header_card.dart';
import 'widgets/profile_menu_card.dart';
import 'widgets/profile_stat_card.dart';

/// Profile screen (`Profil Saya`) bound to the active authenticated user session.
class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.currentUser,
    required this.activeCity,
    required this.favoriteProducts,
    required this.onCityChanged,
    required this.onToggleFavorite,
    required this.onOpenSellTab,
    this.onUpdateUser,
    this.onLogout,
  });

  static const Color _mlKitScanColor = Color(0xFF0284C7);

  final AuthUser? currentUser;
  final String activeCity;
  final List<Product> favoriteProducts;
  final ValueChanged<String> onCityChanged;
  final ValueChanged<String> onToggleFavorite;
  final VoidCallback onOpenSellTab;
  final ValueChanged<AuthUser>? onUpdateUser;
  final VoidCallback? onLogout;

  AuthUser get _resolvedUser =>
      currentUser ??
      AuthUser(
        name: 'Pengguna Revora',
        email: 'pengguna@revora.id',
        city: activeCity,
      );

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showEditProfileSheet(BuildContext context) async {
    final updated = await showModalBottomSheet<AuthUser>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => _EditProfileSheet(
        user: _resolvedUser,
        initialCity: activeCity,
      ),
    );

    if (updated != null) {
      onUpdateUser?.call(updated);
      onCityChanged(updated.city);
      if (context.mounted) {
        _showSnackBar(context, 'Profil berhasil diperbarui.');
      }
    }
  }

  Future<void> _showSettingsSheet(BuildContext context) async {
    final user = _resolvedUser;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    'Pengaturan Akun',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    '${user.name} · ${user.email}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ListTile(
                  leading: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text('Edit Profil'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _showEditProfileSheet(context);
                  },
                ),
                if (onLogout != null)
                  ListTile(
                    leading: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.authError,
                    ),
                    title: const Text(
                      'Keluar Akun',
                      style: TextStyle(color: AppColors.authError),
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      onLogout?.call();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showWishlistSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Wishlist (${favoriteProducts.length})',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                if (favoriteProducts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'Belum ada barang di wishlist. Ketuk ikon hati pada produk di Beranda untuk menyimpannya.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: favoriteProducts.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, color: AppColors.border),
                      itemBuilder: (_, index) {
                        final product = favoriteProducts[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              product.imageAsset,
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                            ),
                          ),
                          title: Text(
                            product.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${product.formattedPrice} · ${product.location}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: 'Hapus dari wishlist',
                            icon: const Icon(
                              Icons.favorite,
                              color: AppColors.primary,
                            ),
                            onPressed: () {
                              onToggleFavorite(product.id);
                              Navigator.of(sheetContext).pop();
                            },
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showMyItemsSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Barang Saya (${_resolvedUser.sellingCount})',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Kamu belum memiliki barang yang sedang dijual. Mulai pasang iklan pertamamu melalui menu Jual.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      onOpenSellTab();
                    },
                    child: const Text('Jual Barang Sekarang'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _resolvedUser;

    final menuItems = <ProfileMenuItem>[
      ProfileMenuItem(
        title: 'Barang Saya',
        icon: Icons.inventory_2_outlined,
        iconColor: AppColors.primary,
        onTap: () => _showMyItemsSheet(context),
      ),
      ProfileMenuItem(
        title: 'Pesanan & QR Serah Terima',
        icon: Icons.qr_code_2_rounded,
        iconColor: AppColors.primary,
        onTap: () => _showSnackBar(
          context,
          'Belum ada pesanan aktif atau QR serah terima.',
        ),
      ),
      ProfileMenuItem(
        title: 'Wishlist',
        icon: Icons.favorite_border_rounded,
        iconColor: AppColors.primary,
        onTap: () => _showWishlistSheet(context),
      ),
      ProfileMenuItem(
        title: 'Riwayat Scan ML Kit',
        icon: Icons.qr_code_scanner_rounded,
        iconColor: _mlKitScanColor,
        onTap: () => _showSnackBar(
          context,
          'Belum ada riwayat scan ML Kit.',
        ),
      ),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _ProfileTopBar(onSettingsTap: () => _showSettingsSheet(context)),
            const SizedBox(height: 16),
            ProfileHeaderCard(
              user: user,
              activeCity: activeCity,
              onEditTap: () => _showEditProfileSheet(context),
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: ProfileStatCard(
                    value: user.sellingCount,
                    label: 'Barang dijual',
                    onTap: () => _showMyItemsSheet(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ProfileStatCard(
                    value: favoriteProducts.length,
                    label: 'Wishlist tersimpan',
                    onTap: () => _showWishlistSheet(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ProfileMenuCard(items: menuItems),
            if (onLogout != null) ...<Widget>[
              const SizedBox(height: 20),
              Center(
                child: OutlinedButton.icon(
                  onPressed: onLogout,
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text('Keluar Akun'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.border),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({
    required this.user,
    required this.initialCity,
  });

  final AuthUser user;
  final String initialCity;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late String _selectedCity;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _usernameController = TextEditingController(
      text: widget.user.resolvedUsername,
    );
    _selectedCity = AppConstants.availableCities.contains(widget.initialCity)
        ? widget.initialCity
        : AppConstants.defaultCity;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final rawUsername = _usernameController.text
        .trim()
        .replaceAll(RegExp(r'^@+'), '')
        .toLowerCase();
    Navigator.of(context).pop(
      widget.user.copyWith(
        name: _nameController.text.trim(),
        username: rawUsername,
        city: _selectedCity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Edit Profil',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.user.email,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey<String>('profile-edit-name-field'),
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama lengkap',
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value?.trim().isEmpty ?? true)
                  ? 'Nama lengkap wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey<String>('profile-edit-username-field'),
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                prefixText: '@',
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value?.trim().isEmpty ?? true)
                  ? 'Username wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedCity,
              decoration: const InputDecoration(
                labelText: 'Kota',
                border: OutlineInputBorder(),
              ),
              items: AppConstants.availableCities
                  .map(
                    (city) => DropdownMenuItem<String>(
                      value: city,
                      child: Text(city),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCity = value);
                }
              },
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Batal'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: _submit,
                  child: const Text('Simpan'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTopBar extends StatelessWidget {
  const _ProfileTopBar({required this.onSettingsTap});

  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Expanded(
          child: Text(
            'Profil Saya',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
        ),
        Material(
          color: AppColors.surface,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onSettingsTap,
            customBorder: const CircleBorder(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.settings_outlined,
                size: 20,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
