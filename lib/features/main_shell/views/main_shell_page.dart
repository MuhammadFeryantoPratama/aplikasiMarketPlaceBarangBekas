import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../shared/widgets/placeholder_feature_page.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../../home/view_models/home_view_model.dart';
import '../../home/views/home_page.dart';
import '../../profile/views/profile_page.dart';

/// Root navigation shell with the 5 Revora tabs (Beranda, Jelajah, Jual, Chat, Profil).
class MainShellPage extends StatefulWidget {
  const MainShellPage({
    super.key,
    this.productRepository = const LocalMockProductRepository(),
    this.currentUser,
    this.onUserUpdated,
    this.onLogout,
  });

  final ProductRepository productRepository;
  final AuthUser? currentUser;
  final ValueChanged<AuthUser>? onUserUpdated;
  final VoidCallback? onLogout;

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  late final HomeViewModel _homeViewModel;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _homeViewModel = HomeViewModel(repository: widget.productRepository);
    final initialCity = widget.currentUser?.city;
    if (initialCity != null && initialCity.isNotEmpty) {
      _homeViewModel.selectCity(initialCity);
    }
  }

  @override
  void dispose() {
    _homeViewModel.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (_currentIndex == index) {
      return;
    }
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomePage(
        viewModel: _homeViewModel,
        onOpenExploreTab: () => _selectTab(1),
        onOpenSellTab: () => _selectTab(2),
      ),
      const PlaceholderFeaturePage(
        title: 'Jelajah Barang',
        subtitle:
            'Pencarian lanjutan, filter harga, kondisi, dan pengurutan akan disambungkan pada tahap berikutnya.',
        icon: Icons.search_rounded,
      ),
      const PlaceholderFeaturePage(
        title: 'Jual Barang (Smart Listing)',
        subtitle:
            'Fitur foto barang dengan ML Kit (saran kategori, tag, dan harga) akan hadir pada tahap berikutnya.',
        icon: Icons.photo_camera_outlined,
      ),
      const PlaceholderFeaturePage(
        title: 'Chat',
        subtitle:
            'Daftar percakapan antara pembeli dan penjual akan disambungkan pada tahap berikutnya.',
        icon: Icons.chat_bubble_outline_rounded,
      ),
      ListenableBuilder(
        listenable: _homeViewModel,
        builder: (context, _) {
          return ProfilePage(
            currentUser: widget.currentUser,
            activeCity: _homeViewModel.selectedCity,
            favoriteProducts: _homeViewModel.favoriteProducts,
            onCityChanged: _homeViewModel.selectCity,
            onToggleFavorite: _homeViewModel.toggleFavorite,
            onOpenSellTab: () => _selectTab(2),
            onUpdateUser: widget.onUserUpdated,
            onLogout: widget.onLogout,
          );
        },
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: _RevoraBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _selectTab,
      ),
    );
  }
}

class _RevoraBottomNavBar extends StatelessWidget {
  const _RevoraBottomNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: <Widget>[
              _NavItem(
                label: 'Beranda',
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                isSelected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavItem(
                label: 'Jelajah',
                icon: Icons.search_rounded,
                activeIcon: Icons.search_rounded,
                isSelected: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              _CenterSellNavItem(
                isSelected: currentIndex == 2,
                onTap: () => onTap(2),
              ),
              _NavItem(
                label: 'Chat',
                icon: Icons.chat_bubble_outline_rounded,
                activeIcon: Icons.chat_bubble_rounded,
                isSelected: currentIndex == 3,
                onTap: () => onTap(3),
              ),
              _NavItem(
                label: 'Profil',
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                isSelected: currentIndex == 4,
                onTap: () => onTap(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.textSecondary;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              isSelected ? activeIcon : icon,
              size: 22,
              color: color,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterSellNavItem extends StatelessWidget {
  const _CenterSellNavItem({
    required this.isSelected,
    required this.onTap,
  });

  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 40,
              height: 36,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryDark : AppColors.primary,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Jual',
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
