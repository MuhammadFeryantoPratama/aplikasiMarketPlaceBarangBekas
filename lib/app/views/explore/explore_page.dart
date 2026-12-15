import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../controllers/home_controller.dart';
import '../../models/product.dart';
import '../../routes/app_routes.dart';
import '../../services/mock_product_service.dart';
import '../../widgets/product_card.dart';
import '../home/widgets/category_filter_bar.dart';
import '../home/widgets/home_search_bar.dart';

enum _ExploreSortOption {
  newest('Terbaru'),
  lowestPrice('Harga Terendah'),
  highestPrice('Harga Tertinggi');

  const _ExploreSortOption(this.label);

  final String label;
}

/// Explore & Search GetX MVC view (`Jelajah Barang`).
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategoryId = MockProductService.allCategoryId;
  String _selectedCondition = 'Semua';
  _ExploreSortOption _sortOption = _ExploreSortOption.newest;
  String _query = '';

  HomeController get _homeController => Get.find<HomeController>();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> _filteredProducts() {
    final normalized = _query.trim().toLowerCase();
    final filtered = _homeController.allProducts.where((product) {
      if (product.status != ProductStatus.active) {
        return false;
      }
      if (_selectedCategoryId != MockProductService.allCategoryId &&
          product.categoryId != _selectedCategoryId) {
        return false;
      }
      if (_selectedCondition != 'Semua' &&
          product.condition != _selectedCondition) {
        return false;
      }
      if (normalized.isEmpty) {
        return true;
      }
      return product.title.toLowerCase().contains(normalized) ||
          product.location.toLowerCase().contains(normalized) ||
          product.brand.toLowerCase().contains(normalized) ||
          product.condition.toLowerCase().contains(normalized);
    }).toList();

    switch (_sortOption) {
      case _ExploreSortOption.newest:
        break;
      case _ExploreSortOption.lowestPrice:
        filtered.sort((a, b) => a.price.compareTo(b.price));
      case _ExploreSortOption.highestPrice:
        filtered.sort((a, b) => b.price.compareTo(a.price));
    }

    return filtered;
  }

  Future<void> _showFilterSheet() async {
    var tempCondition = _selectedCondition;
    var tempSort = _sortOption;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Filter & Urutkan',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Kondisi Barang',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <String>['Semua', 'Like New', 'Very Good', 'Good']
                          .map(
                            (cond) => ChoiceChip(
                              label: Text(cond),
                              selected: tempCondition == cond,
                              selectedColor: AppColors.primary,
                              labelStyle: TextStyle(
                                color: tempCondition == cond
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                              onSelected: (_) =>
                                  setModalState(() => tempCondition = cond),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Urutkan',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _ExploreSortOption.values
                          .map(
                            (opt) => ChoiceChip(
                              label: Text(opt.label),
                              selected: tempSort == opt,
                              selectedColor: AppColors.primary,
                              labelStyle: TextStyle(
                                color: tempSort == opt
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                              onSelected: (_) =>
                                  setModalState(() => tempSort = opt),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                        onPressed: () {
                          setState(() {
                            _selectedCondition = tempCondition;
                            _sortOption = tempSort;
                          });
                          Navigator.of(sheetContext).pop();
                        },
                        child: const Text('Terapkan Filter'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Obx(() {
        final results = _filteredProducts();
        final categories = _homeController.categories.toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Text(
                'Jelajah Barang',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: HomeSearchBar(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                onFilterTap: _showFilterSheet,
              ),
            ),
            const SizedBox(height: 14),
            CategoryFilterBar(
              categories: categories,
              selectedCategoryId: _selectedCategoryId,
              onSelectCategory: (id) =>
                  setState(() => _selectedCategoryId = id),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '${results.length} barang ditemukan',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: _showFilterSheet,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      child: Text(
                        '${_sortOption.label} · $_selectedCondition',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Tidak ada barang yang sesuai dengan filter atau pencarian.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: results.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 254,
                      ),
                      itemBuilder: (context, index) {
                        final product = results[index];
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
        );
      }),
    );
  }
}
