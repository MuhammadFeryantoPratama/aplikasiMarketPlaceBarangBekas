import '../models/category_item.dart';
import '../models/product_dto.dart';

/// Provides initial seed categories and listings when offline or in tests.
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
        brand: 'Sony',
        model: 'WH-1000XM4',
        description:
            'Headphone wireless noise cancelling kondisi sangat mulus, pemakaian pribadi kurang dari 6 bulan. Kelengkapan hard case, kabel USB-C, dan kabel audio original.',
        tags: <String>['#headphone', '#sony', '#wireless', '#anc'],
        sellerName: 'Ucup Pratama',
        sellerRating: 4.9,
        sellerReviewCount: 18,
        barcode: '4548736112162',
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
        brand: 'Canon',
        model: 'EOS M50 Kit 15-45mm',
        description:
            'Kamera mirrorless ringan cocok untuk foto & vlog. Lensa bersih bebas jamur, shutter count rendah, bonus tas kamera dan strap.',
        tags: <String>['#kamera', '#mirrorless', '#canon', '#fotografi'],
        sellerName: 'Rina Sari',
        sellerRating: 4.8,
        sellerReviewCount: 9,
        barcode: '4549292109123',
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
        brand: 'Keychron',
        model: 'K2 V2 Wireless',
        description:
            'Keyboard mekanikal 75% dual mode Bluetooth dan USB-C. Switch tactile empuk, keycaps PBT masih bersih tanpa shine.',
        tags: <String>['#keyboard', '#mechanical', '#wireless'],
        sellerName: 'Ucup Pratama',
        sellerRating: 4.9,
        sellerReviewCount: 18,
        barcode: '6972546100123',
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
        brand: 'Polygon',
        model: 'Urbano 3',
        description:
            'Sepeda lipat ringan rangka alloy, rem cakram pakem, operan gigi halus. Siap gowes santai akhir pekan, bisa COD area Banjarbaru.',
        tags: <String>['#sepeda', '#polygon', '#sepedalipat'],
        sellerName: 'Dimas Putra',
        sellerRating: 4.7,
        sellerReviewCount: 6,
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
        brand: 'Ergotec',
        model: 'Mesh Pro 820',
        description:
            'Kursi kerja sandaran jaring adem, lumbar support nyaman, hidrolik naik turun normal, roda lancar.',
        tags: <String>['#kursikerja', '#ergonomis', '#furnitur'],
        sellerName: 'Nadia Putri',
        sellerRating: 4.8,
        sellerReviewCount: 11,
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
        brand: 'Levis',
        model: 'Trucker Classic L',
        description:
            'Jaket denim biru klasik ukuran L, bahan tebal nyaman, kancing lengkap, baru dipakai 2 kali.',
        tags: <String>['#jaket', '#denim', '#fashion'],
        sellerName: 'Rina Sari',
        sellerRating: 4.8,
        sellerReviewCount: 9,
      ),
    ];
  }
}
