import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:revora/app.dart';
import 'package:revora/app/controllers/auth_controller.dart';
import 'package:revora/app/controllers/chat_controller.dart';
import 'package:revora/app/controllers/home_controller.dart';
import 'package:revora/app/controllers/orders_controller.dart';
import 'package:revora/app/models/auth_user.dart';
import 'package:revora/app/models/order_item.dart';
import 'package:revora/app/services/revora_api_client.dart';
import 'package:revora/app/views/orders/handover_qr_page.dart';
import 'package:revora/app/views/orders/orders_page.dart';

const AuthUser _testUser = AuthUser(
  name: 'Feryanto Pratama',
  email: 'feryanto@revora.id',
);

void main() {
  testWidgets('Renders Revora Masuk & Daftar screen matching reference', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 884));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final mockClient = RevoraApiClient(
      httpClient: MockClient((http.Request request) async {
        if (request.url.path.endsWith('/auth/register')) {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <String, dynamic>{
                'access_token': 'tok-register',
                'user': <String, dynamic>{
                  'id': 2,
                  'name': 'Rahman Pratama',
                  'username': 'rahman',
                  'email': 'rahman@email.com',
                  'city': 'Banjarmasin',
                },
              },
            }),
            201,
          );
        }
        if (request.url.path.endsWith('/categories')) {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 1,
                  'name': 'Elektronik',
                  'slug': 'elektronik',
                },
              ],
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode(<String, dynamic>{'success': true, 'data': <dynamic>[]}),
          200,
        );
      }),
      baseUrl: 'http://localhost:8080/api',
    );

    await tester.pumpWidget(RevoraApp(apiClient: mockClient));

    expect(find.text('Revora'), findsOneWidget);
    expect(
      find.text('Jual beli barang bekas layak pakai lebih mudah dan terpercaya.'),
      findsOneWidget,
    );
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Kata sandi'), findsOneWidget);
    expect(find.text('Lupa sandi?'), findsOneWidget);
    expect(find.text('Masuk ke Akun'), findsOneWidget);
    expect(find.text('Nama lengkap'), findsNothing);

    await tester.tap(find.text('Daftar'));
    await tester.pump();

    expect(find.text('Nama lengkap'), findsOneWidget);
    expect(find.text('Buat Akun Baru'), findsOneWidget);
    expect(find.text('Lupa sandi?'), findsNothing);
  });

  testWidgets('Auth screen validates inputs, toggles password, and signs in', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 884));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final mockClient = RevoraApiClient(
      httpClient: MockClient((http.Request request) async {
        if (request.url.path.endsWith('/auth/register')) {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <String, dynamic>{
                'access_token': 'tok-register',
                'user': <String, dynamic>{
                  'id': 2,
                  'name': 'Rahman Pratama',
                  'username': 'rahman',
                  'email': 'rahman@email.com',
                  'city': 'Banjarmasin',
                },
              },
            }),
            201,
          );
        }
        if (request.url.path.endsWith('/categories')) {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 1,
                  'name': 'Elektronik',
                  'slug': 'elektronik',
                },
              ],
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode(<String, dynamic>{'success': true, 'data': <dynamic>[]}),
          200,
        );
      }),
      baseUrl: 'http://localhost:8080/api',
    );

    await tester.pumpWidget(RevoraApp(apiClient: mockClient));

    // Empty login submit shows validation messages.
    await tester.tap(find.text('Masuk ke Akun'));
    await tester.pump();
    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi'), findsOneWidget);

    // Toggle password visibility.
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // Register validates password length and transitions to MainShellPage.
    await tester.tap(find.text('Daftar'));
    await tester.pump();

    await tester.enterText(
      find.byKey(const ValueKey<String>('register-name-field')),
      'Rahman Pratama',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('register-email-field')),
      'rahman@email.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('register-password-field')),
      '12345',
    );
    await tester.tap(find.text('Buat Akun Baru'));
    await tester.pump();
    expect(find.text('Kata sandi minimal 8 karakter'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('register-password-field')),
      'rahasia123',
    );
    await tester.tap(find.text('Buat Akun Baru'));
    await tester.pumpAndSettle();

    expect(find.text('Rekomendasi untukmu'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pump();
    expect(find.text('Rahman Pratama'), findsOneWidget);

    await tester.tap(find.text('Keluar Akun'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke Akun'), findsOneWidget);
  });

  testWidgets('Auth screen blocks login and shows database error when CI4 unreachable', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 884));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final offlineClient = RevoraApiClient(
      httpClient: MockClient((http.Request request) async {
        throw http.ClientException('Connection refused');
      }),
      baseUrl: 'http://localhost:8080/api',
    );

    await tester.pumpWidget(RevoraApp(apiClient: offlineClient));

    await tester.enterText(
      find.byKey(const ValueKey<String>('login-email-field')),
      'tidakada@email.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('login-password-field')),
      'password123',
    );
    await tester.tap(find.text('Masuk ke Akun'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Tidak terhubung ke database'), findsOneWidget);
    expect(find.text('Masuk ke Akun'), findsOneWidget);
    expect(find.text('Rekomendasi untukmu'), findsNothing);
  });

  testWidgets('Renders Revora Beranda layout matching reference', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const RevoraApp(initialUser: _testUser));

    expect(find.text('Revora'), findsOneWidget);
    expect(find.text('Banjarmasin'), findsOneWidget);
    expect(find.text('Cari laptop, kamera, sepeda...'), findsOneWidget);
    expect(find.text('Rekomendasi untukmu'), findsOneWidget);
    expect(find.text('Lihat semua'), findsOneWidget);
    expect(find.text('Sony WH-1000XM4 Wireless'), findsOneWidget);
    expect(find.text('Rp 2.150.000'), findsOneWidget);
    expect(find.text('Jual barang\ndalam 30 detik'), findsOneWidget);
    expect(find.text('Foto & Jual'), findsOneWidget);
    expect(find.text('Terbaru di sekitarmu'), findsOneWidget);
    expect(find.text('4 barang'), findsOneWidget);

    for (final label in <String>['Beranda', 'Jelajah', 'Jual', 'Chat', 'Profil']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('Category chip filters Terbaru di sekitarmu listings', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const RevoraApp(initialUser: _testUser));

    expect(find.text('4 barang'), findsOneWidget);

    final hobbyChip = find.text('Hobi & Olahraga');
    await tester.ensureVisible(find.text('Semua'));
    await tester.drag(find.byType(ListView).at(1), const Offset(-160, 0));
    await tester.pump();
    await tester.tap(hobbyChip);
    await tester.pump();

    expect(find.text('1 barang'), findsOneWidget);
    expect(find.text('Sepeda Lipat Polygon Urbano'), findsOneWidget);
    expect(find.text('Kursi Kerja Ergonomis Mesh'), findsNothing);
  });

  testWidgets('Favorite toggle and navigation tabs work properly', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const RevoraApp(initialUser: _testUser));

    expect(find.byIcon(Icons.favorite), findsNothing);
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pump();
    expect(find.byIcon(Icons.favorite), findsOneWidget);

    await tester.tap(find.text('Foto & Jual'));
    await tester.pump();
    expect(find.text('Jual Barang'), findsOneWidget);
    expect(find.text('Terbitkan Barang'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pump();
    expect(find.text('Profil'), findsWidgets);
  });

  testWidgets('Profile tab reflects active user data, wishlist count, and edit', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const customUser = AuthUser(
      name: 'Feryanto Pratama',
      email: 'feryanto@revora.id',
      city: 'Banjarmasin',
      rating: 4.9,
      reviewCount: 12,
      sellingCount: 4,
    );

    await tester.pumpWidget(const RevoraApp(initialUser: customUser));

    // Favorite one product from Beranda and verify live wishlist sync on Profil.
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pump();

    await tester.tap(find.text('Profil'));
    await tester.pump();

    expect(find.text('Profil Saya'), findsOneWidget);
    expect(find.text('Feryanto Pratama'), findsOneWidget);
    expect(find.text('@feryanto · Banjarmasin'), findsOneWidget);
    expect(find.text('4.9'), findsOneWidget);
    expect(find.text('(12 ulasan)'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Barang dijual'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Wishlist tersimpan'), findsOneWidget);
    expect(find.text('Barang Saya'), findsOneWidget);
    expect(find.text('Pesanan & Kode Serah Terima'), findsOneWidget);
    expect(find.text('Wishlist'), findsOneWidget);
    expect(find.text('Riwayat Scan ML Kit'), findsOneWidget);

    // Edit user profile and verify updated values are reflected.
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey<String>('profile-edit-name-field')),
      'Feryanto P.',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('profile-edit-username-field')),
      'feryanto_id',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Feryanto P.'), findsOneWidget);
    expect(find.text('@feryanto_id · Banjarmasin'), findsOneWidget);
  });

  testWidgets('Detail Produk, Keranjang, and Serah Terima COD QR flow works', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const RevoraApp(initialUser: _testUser));

    // Open Product Detail from Beranda.
    await tester.tap(find.text('Sony WH-1000XM4 Wireless'));
    await tester.pumpAndSettle();

    expect(find.text('Deskripsi Barang'), findsOneWidget);
    expect(find.text('Chat Penjual'), findsOneWidget);

    // Open Cart and place a COD order to reach Serah Terima COD.
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Keranjang Belanja'), findsOneWidget);
    await tester.tap(find.textContaining('Buat Pesanan'));
    await tester.pumpAndSettle();

    expect(find.text('Serah Terima COD'), findsOneWidget);
    expect(find.text('Kode Unik Serah Terima COD'), findsNothing);
    expect(find.text('Konfirmasi Serah Terima COD'), findsOneWidget);

    final order = Get.find<OrdersController>().orders.first;
    await tester.enterText(
      find.byKey(const ValueKey<String>('handover-token-field')),
      order.handoverToken,
    );
    await tester.tap(find.text('Verifikasi Kode Unik'));
    await tester.pump();

    expect(find.text('Selesai'), findsOneWidget);
  });

  testWidgets('HandoverQrPage shows unique code only when user is seller', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const sellerUser = AuthUser(
      id: 99,
      name: 'Penjual Revora',
      email: 'penjual@revora.id',
    );
    await tester.pumpWidget(const RevoraApp(initialUser: sellerUser));

    final ordersController = Get.find<OrdersController>();
    final seedProduct = ordersController.orders.first.product;
    ordersController.orders.insert(
      0,
      CodOrder(
        id: 'ord-seller-1',
        product: seedProduct,
        handoverToken: 'REV-COD-7777',
        createdLabel: 'Baru saja',
        buyerId: 12,
        sellerId: 99,
      ),
    );

    Get.to<void>(() => const HandoverQrPage(orderId: 'ord-seller-1'));
    await tester.pumpAndSettle();

    expect(find.text('Kode Unik Serah Terima COD'), findsOneWidget);
    expect(find.text('REV-COD-7777'), findsOneWidget);
    expect(find.text('Konfirmasi Serah Terima COD'), findsNothing);
  });

  testWidgets('Jelajah, Chat Penjual, Jual Barang, and Barang Saya work', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const RevoraApp(initialUser: _testUser));

    // Jelajah tab shows all active listings.
    await tester.tap(find.text('Jelajah'));
    await tester.pump();
    expect(find.text('Jelajah Barang'), findsOneWidget);
    expect(find.text('6 barang ditemukan'), findsOneWidget);

    // Chat tab opens conversation and sends message.
    await tester.tap(find.text('Chat'));
    await tester.pump();
    await tester.tap(find.text('Ucup Pratama').first);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey<String>('chat-input-field')),
      'Siap ketemu sore ini!',
    );
    await tester.tap(find.byKey(const ValueKey<String>('chat-send-button')));
    await tester.pump();
    expect(find.text('Siap ketemu sore ini!'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    // Sell tab applies Smart Listing suggestion and publishes item.
    await tester.tap(find.text('Jual'));
    await tester.pump();
    await tester.tap(find.text('Terapkan Saran'));
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey<String>('sell-title-field')),
      'Headphone Test Revora',
    );
    await tester.ensureVisible(find.text('Terbitkan Barang'));
    await tester.tap(find.text('Terbitkan Barang'));
    await tester.pumpAndSettle();
    ScaffoldMessenger.of(
      tester.element(find.byType(Scaffold).first),
    ).hideCurrentSnackBar();
    await tester.pumpAndSettle();

    expect(find.text('Headphone Test Revora'), findsWidgets);

    // Profil -> Barang Saya displays newly published listing.
    await tester.tap(find.text('Profil'));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.inventory_2_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Headphone Test Revora'), findsOneWidget);
    await tester.tap(find.text('Tandai Terjual'));
    await tester.pump();
    expect(find.text('Terjual (1)'), findsOneWidget);
  });

  testWidgets('Seller cannot buy own product and sees COD code in Barang Saya', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const sellerUser = AuthUser(
      id: 77,
      name: 'Penjual Mandiri',
      email: 'penjual77@revora.id',
    );
    await tester.pumpWidget(const RevoraApp(initialUser: sellerUser));

    // Publish a product owned by current user.
    await tester.tap(find.text('Jual'));
    await tester.pump();
    await tester.tap(find.text('Terapkan Saran'));
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey<String>('sell-title-field')),
      'Kamera Milik Sendiri',
    );
    await tester.ensureVisible(find.text('Terbitkan Barang'));
    await tester.tap(find.text('Terbitkan Barang'));
    await tester.pumpAndSettle();
    ScaffoldMessenger.of(
      tester.element(find.byType(Scaffold).first),
    ).hideCurrentSnackBar();
    await tester.pumpAndSettle();

    // Open product detail and confirm buy/chat buttons are hidden for own item.
    final ownItemFinder = find.text('Kamera Milik Sendiri').first;
    await tester.ensureVisible(ownItemFinder);
    await tester.tap(ownItemFinder);
    await tester.pumpAndSettle();
    expect(find.text('+ Keranjang'), findsNothing);
    expect(find.text('Chat Penjual'), findsNothing);
    expect(find.text('Kelola di Barang Saya'), findsOneWidget);

    // Attach a COD order for this listing and check Barang Saya shows the unique code.
    final ordersController = Get.find<OrdersController>();
    final ownProduct = ordersController.orders.first.product.copyWith(
      id: Get.find<HomeController>().myListings.first.id,
      title: 'Kamera Milik Sendiri',
      isOwnedByCurrentUser: true,
    );
    ordersController.orders.insert(
      0,
      CodOrder(
        id: 'ord-own-1',
        product: ownProduct,
        handoverToken: 'REV-COD-9090',
        createdLabel: 'Baru saja',
        buyerId: 10,
        sellerId: 77,
      ),
    );

    await tester.tap(find.text('Kelola di Barang Saya'));
    await tester.pumpAndSettle();

    expect(find.text('Kode Unik COD Pembeli'), findsOneWidget);
    expect(find.text('REV-COD-9090'), findsOneWidget);
    expect(find.text('Detail COD'), findsOneWidget);
  });

  testWidgets('Report listing dialog and post-COD seller review work cleanly', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const RevoraApp(initialUser: _testUser));

    // Open Product Detail and submit a moderation report.
    await tester.tap(find.text('Sony WH-1000XM4 Wireless'));
    await tester.pumpAndSettle();

    final reportButton =
        find.byKey(const ValueKey<String>('report-listing-button'));
    await tester.ensureVisible(reportButton);
    await tester.tap(reportButton);
    await tester.pumpAndSettle();

    expect(find.text('Laporkan Barang'), findsWidgets);
    await tester.enterText(
      find.byKey(const ValueKey<String>('report-description-field')),
      'Ada nomor telepon di foto.',
    );
    await tester.tap(find.text('Kirim Laporan'));
    await tester.pumpAndSettle();

    expect(
      find.text('Laporan berhasil dikirim untuk ditinjau moderator.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Checkout order, complete COD handover, and submit 5-star review.
    final cartIcon = find.byIcon(Icons.shopping_cart_outlined);
    await tester.ensureVisible(cartIcon);
    await tester.tap(cartIcon);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Buat Pesanan'));
    await tester.pumpAndSettle();

    final order = Get.find<OrdersController>().orders.first;
    await tester.enterText(
      find.byKey(const ValueKey<String>('handover-token-field')),
      order.handoverToken,
    );
    await tester.tap(find.text('Verifikasi Kode Unik'));
    await tester.pump();
    ScaffoldMessenger.of(
      tester.element(find.byKey(const ValueKey<String>('submit-review-button'))),
    ).clearSnackBars();
    await tester.pumpAndSettle();

    final reviewButton =
        find.byKey(const ValueKey<String>('submit-review-button'));
    await tester.ensureVisible(reviewButton);
    await tester.tap(find.byKey(const ValueKey<String>('review-star-5')));
    await tester.pump();
    await tester.tap(reviewButton);
    await tester.pumpAndSettle();

    expect(find.text('Ulasan Penjual Terkirim'), findsOneWidget);
  });

  testWidgets('Scan Benda dialog and ML Kit object detection preview work in SellPage', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const RevoraApp(initialUser: _testUser));

    await tester.tap(find.text('Jual'));
    await tester.pump();

    expect(find.text('Scan Barcode'), findsNothing);
    expect(find.byKey(const ValueKey<String>('sell-scan-object-button')), findsOneWidget);
    expect(find.textContaining('Benda terdeteksi:'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('sell-scan-object-button')));
    await tester.pumpAndSettle();

    expect(find.text('Scan Benda Baru (ML Kit)'), findsOneWidget);
    expect(find.text('Scan Kamera'), findsWidgets);
    expect(find.text('Pilih Galeri'), findsWidgets);
  });

  testWidgets('Chat clears on logout and OrdersPage hides seller-side orders', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const userA = AuthUser(
      id: 10,
      name: 'User A',
      email: 'a@revora.id',
      accessToken: 'tok-a',
    );
    const userB = AuthUser(
      id: 20,
      name: 'User B',
      email: 'b@revora.id',
      accessToken: 'tok-b',
    );

    final mockClient = RevoraApiClient(
      httpClient: MockClient((http.Request request) async {
        final authHeader = request.headers['Authorization'] ?? '';
        if (request.url.path.endsWith('/categories')) {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 1,
                  'name': 'Elektronik',
                  'slug': 'elektronik',
                },
              ],
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/conversations')) {
          if (authHeader.contains('tok-a')) {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'data': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'id': 1,
                    'product_id': 1,
                    'buyer_id': 10,
                    'seller_id': 2,
                    'product_title': 'Barang Chat User A',
                    'product_price': 100000,
                    'product_image_url': 'assets/images/headphones.jpg',
                    'buyer_name': 'User A',
                    'seller_name': 'Penjual X',
                    'seller_city': 'Banjarmasin',
                  },
                ],
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode(<String, dynamic>{'success': true, 'data': <dynamic>[]}),
            200,
          );
        }
        if (request.url.path.endsWith('/orders') && request.method == 'GET') {
          if (authHeader.contains('tok-b')) {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'data': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'id': 'ord-selling',
                    'product_id': '1',
                    'buyer_id': '99',
                    'seller_id': '20',
                    'product_title': 'Barang Yang Saya Jual',
                    'product_location': 'Banjarmasin',
                    'product_image_url': 'assets/images/headphones.jpg',
                    'seller_name': 'User B',
                    'price': '150000',
                    'handover_token': 'REV-COD-1111',
                    'status': 'pending_handover',
                  },
                  <String, dynamic>{
                    'id': 'ord-buying',
                    'product_id': '2',
                    'buyer_id': '20',
                    'seller_id': '99',
                    'product_title': 'Barang Yang Saya Beli',
                    'product_location': 'Banjarmasin',
                    'product_image_url': 'assets/images/camera.jpg',
                    'seller_name': 'Penjual Lain',
                    'price': '250000',
                    'handover_token': 'REV-COD-2222',
                    'status': 'pending_handover',
                  },
                ],
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode(<String, dynamic>{'success': true, 'data': <dynamic>[]}),
            200,
          );
        }
        return http.Response(
          jsonEncode(<String, dynamic>{'success': true, 'data': <dynamic>[]}),
          200,
        );
      }),
      baseUrl: 'http://localhost:8080/api',
      authToken: 'tok-a',
    );

    await tester.pumpWidget(RevoraApp(initialUser: userA, apiClient: mockClient));
    await tester.pumpAndSettle();

    expect(
      Get.find<ChatController>().conversations.any(
        (c) => c.productTitle == 'Barang Chat User A',
      ),
      isTrue,
    );

    Get.find<AuthController>().logout();
    await tester.pumpAndSettle();
    expect(Get.find<ChatController>().conversations, isEmpty);

    mockClient.authToken = 'tok-b';
    Get.find<AuthController>().currentUser.value = userB;
    await tester.pumpAndSettle();

    expect(
      Get.find<ChatController>().conversations.any(
        (c) => c.productTitle == 'Barang Chat User A',
      ),
      isFalse,
    );

    final ordersController = Get.find<OrdersController>();
    final seedProduct = Get.find<HomeController>().allProducts.first;
    ordersController.orders.assignAll(<CodOrder>[
      CodOrder(
        id: 'ord-selling',
        product: seedProduct.copyWith(title: 'Barang Yang Saya Jual'),
        handoverToken: 'REV-COD-1111',
        createdLabel: 'Baru saja',
        buyerId: 99,
        sellerId: 20,
      ),
      CodOrder(
        id: 'ord-buying',
        product: seedProduct.copyWith(title: 'Barang Yang Saya Beli'),
        handoverToken: 'REV-COD-2222',
        createdLabel: 'Baru saja',
        buyerId: 20,
        sellerId: 99,
      ),
    ]);

    Get.to<void>(() => const OrdersPage());
    await tester.pumpAndSettle();

    expect(find.text('Barang Yang Saya Beli'), findsOneWidget);
    expect(find.text('Pembelian'), findsOneWidget);
    expect(find.textContaining('REV-COD-2222'), findsNothing);

    expect(find.text('Barang Yang Saya Jual'), findsOneWidget);
    expect(find.text('Penjualan'), findsOneWidget);
    expect(find.textContaining('REV-COD-1111'), findsOneWidget);
  });
}
