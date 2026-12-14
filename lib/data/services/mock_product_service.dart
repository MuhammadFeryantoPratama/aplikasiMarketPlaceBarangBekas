import '../../domain/models/category_item.dart';
import '../models/product_dto.dart';

/// Provides initial seed categories and listings before REST API integration.
class MockProductService {
  const MockProductService();

  static const String allCategoryId = 'all';

  List<CategoryItem> fetchCategories() {
    return const <CategoryItem>[
      CategoryItem(id: allCategoryId, label: 'Semua'),
      CategoryItem(id: 'elektronik', label: 'Elektronik'),
      CategoryItem(id: 'hobi', label: 'Hobi & Olahraga'),
      CategoryItem(id: 'furnitur', label: 'Furnitur'),
      CategoryItem(id: 'fashion', label: 'Fashion'),
    ];
  }

  List<ProductDto> fetchProducts() {
    return const <ProductDto>[
      ProductDto(
        id: 'prod-1',
        title: 'Sony WH-1000XM4 Wireless',
        price: 2150000,
        condition: 'Like New',
        location: 'Banjarmasin',
        categoryId: 'elektronik',
        imageAsset: 'assets/images/headphones.jpg',
        isRecommended: true,
        isLatest: false,
      ),
      ProductDto(
        id: 'prod-2',
        title: 'Kamera Mirrorless Kit 15-45mm',
        price: 4400000,
        condition: 'Very Good',
        location: 'Banjarbaru',
        categoryId: 'elektronik',
        imageAsset: 'assets/images/camera.jpg',
        isRecommended: true,
        isLatest: false,
      ),
      ProductDto(
        id: 'prod-3',
        title: 'Keyboard Mekanikal Wireless',
        price: 680000,
        condition: 'Like New',
        location: 'Banjarmasin',
        categoryId: 'elektronik',
        imageAsset: 'assets/images/keyboard.jpg',
        isRecommended: true,
        isLatest: true,
      ),
      ProductDto(
        id: 'prod-4',
        title: 'Sepeda Lipat Polygon Urbano',
        price: 1850000,
        condition: 'Very Good',
        location: 'Banjarbaru',
        categoryId: 'hobi',
        imageAsset: 'assets/images/folding_bike.jpg',
        isRecommended: false,
        isLatest: true,
      ),
      ProductDto(
        id: 'prod-5',
        title: 'Kursi Kerja Ergonomis Mesh',
        price: 750000,
        condition: 'Good',
        location: 'Banjarmasin',
        categoryId: 'furnitur',
        imageAsset: 'assets/images/office_chair.jpg',
        isRecommended: false,
        isLatest: true,
      ),
      ProductDto(
        id: 'prod-6',
        title: 'Jaket Denim Classic Fit L',
        price: 185000,
        condition: 'Like New',
        location: 'Martapura',
        categoryId: 'fashion',
        imageAsset: 'assets/images/denim_jacket.jpg',
        isRecommended: false,
        isLatest: true,
      ),
    ];
  }
}
