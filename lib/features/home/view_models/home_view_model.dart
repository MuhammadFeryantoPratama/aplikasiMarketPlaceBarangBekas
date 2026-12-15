import 'package:flutter/foundation.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/services/mock_product_service.dart';
import '../../../domain/models/category_item.dart';
import '../../../domain/models/product.dart';

/// Manages the state and user interactions for the Revora Home (`Beranda`) screen.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({required this._repository}) {
    _loadInitialData();
  }

  final ProductRepository _repository;

  List<CategoryItem> _categories = const <CategoryItem>[];
  List<Product> _allProducts = const <Product>[];
  String _selectedCity = AppConstants.defaultCity;
  String _selectedCategoryId = MockProductService.allCategoryId;
  String _searchQuery = '';

  List<CategoryItem> get categories => _categories;
  String get selectedCity => _selectedCity;
  String get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;

  List<Product> get favoriteProducts =>
      _allProducts.where((product) => product.isFavorite).toList();

  int get wishlistCount => favoriteProducts.length;

  List<Product> get recommendedProducts {
    return _allProducts
        .where((product) => product.isRecommended && _matchesQuery(product))
        .toList();
  }

  List<Product> get latestProducts {
    return _allProducts.where((product) {
      if (!product.isLatest) {
        return false;
      }
      final matchesCategory =
          _selectedCategoryId == MockProductService.allCategoryId ||
              product.categoryId == _selectedCategoryId;
      return matchesCategory && _matchesQuery(product);
    }).toList();
  }

  void _loadInitialData() {
    _categories = _repository.getCategories();
    _allProducts = _repository.getProducts();
  }

  bool _matchesQuery(Product product) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return true;
    }
    return product.title.toLowerCase().contains(query) ||
        product.location.toLowerCase().contains(query) ||
        product.condition.toLowerCase().contains(query);
  }

  void selectCity(String city) {
    if (_selectedCity == city) {
      return;
    }
    _selectedCity = city;
    notifyListeners();
  }

  void selectCategory(String categoryId) {
    if (_selectedCategoryId == categoryId) {
      return;
    }
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }
    _searchQuery = query;
    notifyListeners();
  }

  void toggleFavorite(String productId) {
    _allProducts = _allProducts
        .map(
          (product) => product.id == productId
              ? product.copyWith(isFavorite: !product.isFavorite)
              : product,
        )
        .toList();
    notifyListeners();
  }
}
