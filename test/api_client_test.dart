import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:revora/app/controllers/auth_controller.dart';
import 'package:revora/app/controllers/home_controller.dart';
import 'package:revora/app/controllers/orders_controller.dart';
import 'package:revora/app/models/product.dart';
import 'package:revora/app/services/product_repository.dart';
import 'package:revora/app/services/revora_api_client.dart';

void main() {
  tearDown(() {
    Get.reset();
  });

  test('AuthController.loginRemote stores token and parses CI4 user', () async {
    final mockHttp = MockClient((http.Request request) async {
      expect(request.url.path, endsWith('/auth/login'));
      return http.Response(
        jsonEncode(<String, dynamic>{
          'success': true,
          'data': <String, dynamic>{
            'access_token': 'tok-123',
            'token_type': 'Bearer',
            'user': <String, dynamic>{
              'id': 1,
              'name': 'Feryanto Pratama',
              'username': 'feryanto',
              'email': 'feryanto@revora.id',
              'city': 'Banjarmasin',
              'rating': 4.9,
              'review_count': 12,
            },
          },
        }),
        200,
      );
    });

    final client = RevoraApiClient(
      httpClient: mockHttp,
      baseUrl: 'http://localhost:8080/api',
    );
    final authController = AuthController(apiClient: client);

    final user = await authController.loginRemote(
      email: 'feryanto@revora.id',
      password: 'password123',
    );

    expect(user.id, 1);
    expect(user.name, 'Feryanto Pratama');
    expect(user.accessToken, 'tok-123');
    expect(client.authToken, 'tok-123');
  });

  test('AuthController.loginRemote throws ApiServerException on 401', () async {
    final mockHttp = MockClient((http.Request request) async {
      return http.Response(
        jsonEncode(<String, dynamic>{
          'success': false,
          'error': <String, dynamic>{
            'code': 'INVALID_CREDENTIALS',
            'message': 'Email atau kata sandi salah.',
          },
        }),
        401,
      );
    });

    final client = RevoraApiClient(
      httpClient: mockHttp,
      baseUrl: 'http://localhost:8080/api',
    );
    final authController = AuthController(apiClient: client);

    expect(
      () => authController.loginRemote(
        email: 'feryanto@revora.id',
        password: 'wrong',
      ),
      throwsA(isA<ApiServerException>()),
    );
  });

  test('AuthController.loginRemote throws ApiConnectionException when offline', () async {
    final mockHttp = MockClient((http.Request request) async {
      throw http.ClientException('Connection refused');
    });

    final client = RevoraApiClient(
      httpClient: mockHttp,
      baseUrl: 'http://localhost:8080/api',
    );
    final authController = AuthController(apiClient: client);

    await expectLater(
      () => authController.loginRemote(
        email: 'feryanto@revora.id',
        password: 'password123',
      ),
      throwsA(
        isA<ApiConnectionException>().having(
          (e) => e.message,
          'message',
          startsWith('Tidak terhubung ke database'),
        ),
      ),
    );
    expect(authController.isAuthenticated, isFalse);
  });

  test('HomeController.syncFromApi loads CI4 categories and products', () async {
    final mockHttp = MockClient((http.Request request) async {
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
      if (request.url.path.endsWith('/products')) {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'success': true,
            'data': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 10,
                'user_id': 1,
                'category_id': 1,
                'category_slug': 'elektronik',
                'title': 'Laptop Bekas Mulus',
                'price': 5200000,
                'condition': 'Like New',
                'location': 'Banjarmasin',
                'image_url': 'assets/images/keyboard.jpg',
                'is_recommended': false,
                'is_latest': true,
                'status': 'active',
                'seller_name': 'Feryanto Pratama',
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
    });

    final client = RevoraApiClient(
      httpClient: mockHttp,
      baseUrl: 'http://localhost:8080/api',
      authToken: 'tok-123',
    );
    final homeController = HomeController(
      repository: const LocalMockProductRepository(),
      apiClient: client,
    )..onInit();

    await homeController.syncFromApi(currentUserId: 1);

    expect(homeController.latestProducts.length, 1);
    expect(homeController.latestProducts.first.title, 'Laptop Bekas Mulus');
    expect(homeController.latestProducts.first.isOwnedByCurrentUser, isTrue);
  });

  test('HomeController.syncFromApi preserves pending local owned listings', () async {
    final mockHttp = MockClient((http.Request request) async {
      if (request.url.path.endsWith('/categories')) {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'success': true,
            'data': <Map<String, dynamic>>[
              <String, dynamic>{'id': 1, 'name': 'Elektronik', 'slug': 'elektronik'},
            ],
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/products')) {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'success': true,
            'data': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 10,
                'user_id': 2,
                'category_id': 1,
                'category_slug': 'elektronik',
                'title': 'Barang Orang Lain',
                'price': 100000,
                'condition': 'Good',
                'location': 'Banjarmasin',
                'image_url': 'assets/images/keyboard.jpg',
                'is_recommended': false,
                'is_latest': true,
                'status': 'active',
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
    });

    final client = RevoraApiClient(
      httpClient: mockHttp,
      baseUrl: 'http://localhost:8080/api',
      authToken: 'tok-123',
    );
    final homeController = HomeController(
      repository: const LocalMockProductRepository(),
      apiClient: client,
    )..onInit();

    homeController.addProduct(
      const Product(
        id: 'prod-123456',
        title: 'Barang Baru Saya',
        price: 250000,
        condition: 'Like New',
        location: 'Banjarmasin',
        categoryId: 'elektronik',
        imageAsset: 'assets/images/headphones.jpg',
        isOwnedByCurrentUser: true,
      ),
    );

    await homeController.syncFromApi(currentUserId: 1);

    expect(
      homeController.myListings.any((p) => p.title == 'Barang Baru Saya'),
      isTrue,
    );
  });

  test('OrdersController aliases local order id to server order id after sync', () async {
    final mockHttp = MockClient((http.Request request) async {
      if (request.method == 'POST' && request.url.path.endsWith('/orders')) {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'success': true,
            'data': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 42,
                'product_id': 1,
                'buyer_id': 10,
                'seller_id': 2,
                'price': 2150000,
                'handover_token': 'REV-COD-4242',
                'status': 'pending_handover',
              },
            ],
          }),
          201,
        );
      }
      if (request.method == 'GET' && request.url.path.endsWith('/orders')) {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'success': true,
            'data': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 42,
                'product_id': 1,
                'buyer_id': 10,
                'seller_id': 2,
                'product_title': 'Sony WH-1000XM4 Wireless',
                'product_location': 'Banjarmasin',
                'product_image_url': 'assets/images/headphones.jpg',
                'seller_name': 'Ucup Pratama',
                'price': 2150000,
                'handover_token': 'REV-COD-4242',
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
    });

    final client = RevoraApiClient(
      httpClient: mockHttp,
      baseUrl: 'http://localhost:8080/api',
      authToken: 'tok-123',
    );
    final ordersController = OrdersController(apiClient: client);

    final created = ordersController.createOrders(const <Product>[
      Product(
        id: '1',
        title: 'Sony WH-1000XM4 Wireless',
        price: 2150000,
        condition: 'Like New',
        location: 'Banjarmasin',
        categoryId: 'elektronik',
        imageAsset: 'assets/images/headphones.jpg',
      ),
    ]);

    await Future<void>.delayed(const Duration(milliseconds: 50));

    final resolved = ordersController.findById(created.first.id);
    expect(resolved, isNotNull);
    expect(resolved!.id, '42');
    expect(resolved.handoverToken, 'REV-COD-4242');
  });
}
