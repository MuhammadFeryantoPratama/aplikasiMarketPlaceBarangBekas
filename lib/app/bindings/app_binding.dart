import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/cart_controller.dart';
import '../controllers/chat_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/main_shell_controller.dart';
import '../controllers/ml_scan_controller.dart';
import '../controllers/orders_controller.dart';
import '../models/auth_user.dart';
import '../models/product.dart';
import '../services/product_repository.dart';
import '../services/revora_api_client.dart';

/// Registers all GetX controllers and services for the Revora application.
class AppBinding extends Bindings {
  AppBinding({
    this.initialUser,
    this.apiClient,
    this.productRepository = const LocalMockProductRepository(),
  });

  final AuthUser? initialUser;
  final RevoraApiClient? apiClient;
  final ProductRepository productRepository;

  @override
  void dependencies() {
    final resolvedClient = apiClient ?? RevoraApiClient();

    Get.put<RevoraApiClient>(resolvedClient, permanent: true);
    Get.put<ProductRepository>(productRepository, permanent: true);

    Get.put<AuthController>(
      AuthController(apiClient: resolvedClient, initialUser: initialUser),
      permanent: true,
    );

    final homeController = Get.put<HomeController>(
      HomeController(repository: productRepository, apiClient: resolvedClient),
      permanent: true,
    );

    final seedProducts = homeController.allProducts;

    Get.put<CartController>(
      CartController(
        apiClient: resolvedClient,
        initialProducts: seedProducts.length >= 3
            ? <Product>[seedProducts[0], seedProducts[2]]
            : seedProducts,
      ),
      permanent: true,
    );

    Get.put<ChatController>(
      ChatController(seedProducts: seedProducts, apiClient: resolvedClient),
      permanent: true,
    );

    Get.put<OrdersController>(
      OrdersController(
        apiClient: resolvedClient,
        initialOrderProduct:
            seedProducts.isNotEmpty ? seedProducts.first : null,
      ),
      permanent: true,
    );

    Get.put<MlScanController>(
      MlScanController(apiClient: resolvedClient),
      permanent: true,
    );

    Get.put<MainShellController>(
      MainShellController(),
      permanent: true,
    );
  }
}
