import '../models/category_item.dart';
import '../models/product.dart';
import 'mock_product_service.dart';

/// Contract for loading marketplace categories and product listings.
abstract interface class ProductRepository {
  List<CategoryItem> getCategories();

  List<Product> getProducts();
}

/// Local mock implementation used as initial seed and offline fallback.
class LocalMockProductRepository implements ProductRepository {
  const LocalMockProductRepository({
    this._service = const MockProductService(),
  });

  final MockProductService _service;

  @override
  List<CategoryItem> getCategories() => _service.fetchCategories();

  @override
  List<Product> getProducts() =>
      _service.fetchProducts().map((dto) => dto.toModel()).toList();
}
