import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/models/product.dart';
import '../../../shared/widgets/product_card.dart';
import '../view_models/home_view_model.dart';
import 'widgets/category_filter_bar.dart';
import 'widgets/home_header.dart';
import 'widgets/home_search_bar.dart';
import 'widgets/sell_banner_card.dart';

/// Primary marketplace feed screen (`Beranda`) matching the Revora reference layout.
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.viewModel,
    required this.onOpenSellTab,
    required this.onOpenExploreTab,
  });

  final HomeViewModel viewModel;
  final VoidCallback onOpenSellTab;
  final VoidCallback onOpenExploreTab;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showCityPicker() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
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
                  final isCurrent = city == widget.viewModel.selectedCity;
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
                    onTap: () => Navigator.of(context).pop(city),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null) {
      widget.viewModel.selectCity(selected);
    }
  }

  void _onProductTap(Product product) {
    _showMessage('${product.title} • ${product.formattedPrice}');
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final recommended = widget.viewModel.recommendedProducts;
          final latest = widget.viewModel.latestProducts;

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: HomeHeader(
                    selectedCity: widget.viewModel.selectedCity,
                    onLocationTap: _showCityPicker,
                    onNotificationTap: () => _showMessage(
                      'Belum ada notifikasi baru.',
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: HomeSearchBar(
                    controller: _searchController,
                    onChanged: widget.viewModel.updateSearchQuery,
                    onFilterTap: widget.onOpenExploreTab,
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _SectionHeader(
                    title: 'Rekomendasi untukmu',
                    trailing: InkWell(
                      onTap: widget.onOpenExploreTab,
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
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
                            onTap: () => _onProductTap(product),
                            onToggleFavorite: () =>
                                widget.viewModel.toggleFavorite(product.id),
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SellBannerCard(onSellTap: widget.onOpenSellTab),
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
                  categories: widget.viewModel.categories,
                  selectedCategoryId: widget.viewModel.selectedCategoryId,
                  onSelectCategory: widget.viewModel.selectCategory,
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
                          onTap: () => _onProductTap(product),
                          onToggleFavorite: () =>
                              widget.viewModel.toggleFavorite(product.id),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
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
