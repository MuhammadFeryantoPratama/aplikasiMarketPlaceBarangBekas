import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/main_shell_controller.dart';
import '../../routes/app_routes.dart';
import '../../widgets/product_card.dart';
import 'widgets/category_filter_bar.dart';
import 'widgets/home_header.dart';
import 'widgets/home_search_bar.dart';
import 'widgets/sell_banner_card.dart';

/// Primary marketplace feed GetX MVC view (`Beranda`).
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();

  HomeController get _homeController => Get.find<HomeController>();
  CartController get _cartController => Get.find<CartController>();
  MainShellController get _shellController => Get.find<MainShellController>();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showCityPicker() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Pilih Lokasi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                ...AppConstants.availableCities.map((city) {
                  final isCurrent = city == _homeController.selectedCity.value;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    leading: Icon(
                      Icons.location_on_outlined,
                      color: isCurrent
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    title: Text(
                      city,
                      style: TextStyle(
                        fontWeight:
                            isCurrent ? FontWeight.w700 : FontWeight.w500,
                        color: isCurrent
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                    trailing: isCurrent
                        ? const Icon(Icons.check, color: AppColors.primary)
                        : null,
                    onTap: () => Navigator.of(sheetContext).pop(city),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null) {
      _homeController.selectCity(selected);
    }
  }

  Future<void> _showNotificationsSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return const SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(18, 18, 18, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Notifikasi',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primaryTint,
                    child: Icon(
                      Icons.chat_bubble_outline_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                  title: Text(
                    'Pesan baru dari Ucup Pratama',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Siap ketemuan COD sore ini untuk Sony WH-1000XM4.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                Divider(height: 1, color: AppColors.border),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primaryTint,
                    child: Icon(
                      Icons.confirmation_number_outlined,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                  title: Text(
                    'Kode unik serah terima COD aktif',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Kode REV-COD-8492 siap diverifikasi saat pertemuan.',
                    style: TextStyle(fontSize: 12),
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
    return SafeArea(
      child: Obx(() {
        final recommended = _homeController.recommendedProducts;
        final latest = _homeController.latestProducts;
        final categories = _homeController.categories.toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: HomeHeader(
                  selectedCity: _homeController.selectedCity.value,
                  cartCount: _cartController.totalCount,
                  onCartTap: () => Get.toNamed<void>(AppRoutes.cart),
                  onLocationTap: _showCityPicker,
                  onNotificationTap: _showNotificationsSheet,
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: HomeSearchBar(
                  controller: _searchController,
                  onChanged: _homeController.updateSearchQuery,
                  onFilterTap: () => _shellController.selectTab(1),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _SectionHeader(
                  title: 'Rekomendasi untukmu',
                  trailing: InkWell(
                    onTap: () => _shellController.selectTab(1),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: Text(
                        'Lihat semua',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (recommended.isEmpty)
                const _EmptyProductsNotice(
                  message: 'Tidak ada rekomendasi yang cocok dengan pencarian.',
                )
              else
                SizedBox(
                  height: 254,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: recommended.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final product = recommended[index];
                      return SizedBox(
                        width: 164,
                        child: ProductCard(
                          product: product,
                          imageHeight: 130,
                          onTap: () => Get.toNamed<void>(
                            AppRoutes.productDetail,
                            arguments: product.id,
                          ),
                          onToggleFavorite: () =>
                              _homeController.toggleFavorite(product.id),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SellBannerCard(
                  onSellTap: () => _shellController.selectTab(2),
                ),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _SectionHeader(
                  title: 'Terbaru di sekitarmu',
                  trailing: Text(
                    '${latest.length} barang',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              CategoryFilterBar(
                categories: categories,
                selectedCategoryId: _homeController.selectedCategoryId.value,
                onSelectCategory: _homeController.selectCategory,
              ),
              const SizedBox(height: 14),
              if (latest.isEmpty)
                const _EmptyProductsNotice(
                  message: 'Belum ada barang pada kategori atau kata kunci ini.',
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: latest.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 254,
                    ),
                    itemBuilder: (context, index) {
                      final product = latest[index];
                      return ProductCard(
                        product: product,
                        imageHeight: 130,
                        onTap: () => Get.toNamed<void>(
                          AppRoutes.productDetail,
                          arguments: product.id,
                        ),
                        onToggleFavorite: () =>
                            _homeController.toggleFavorite(product.id),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.trailing,
  });

  final String title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.2,
            ),
          ),
        ),
        const SizedBox(width: 8),
        trailing,
      ],
    );
  }
}

class _EmptyProductsNotice extends StatelessWidget {
  const _EmptyProductsNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
