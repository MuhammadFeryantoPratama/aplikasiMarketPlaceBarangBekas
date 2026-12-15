import 'package:get/get.dart';

import '../views/auth/auth_page.dart';
import '../views/cart/cart_page.dart';
import '../views/chat/chat_detail_page.dart';
import '../views/main_shell/main_shell_page.dart';
import '../views/my_listings/my_listings_page.dart';
import '../views/orders/handover_qr_page.dart';
import '../views/orders/orders_page.dart';
import '../views/products/product_detail_page.dart';
import '../views/sell/scan_history_page.dart';
import 'app_routes.dart';

/// GetX route table mapping named routes to MVC views.
abstract final class AppPages {
  static final List<GetPage<dynamic>> pages = <GetPage<dynamic>>[
    GetPage<dynamic>(
      name: AppRoutes.auth,
      page: () => const AuthPage(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.mainShell,
      page: () => const MainShellPage(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.productDetail,
      page: () => ProductDetailPage(
        productId: (Get.arguments ?? '').toString(),
      ),
    ),
    GetPage<dynamic>(
      name: AppRoutes.cart,
      page: () => const CartPage(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.chatDetail,
      page: () => ChatDetailPage(
        conversationId: (Get.arguments ?? '').toString(),
      ),
    ),
    GetPage<dynamic>(
      name: AppRoutes.orders,
      page: () => const OrdersPage(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.handoverQr,
      page: () => HandoverQrPage(
        orderId: (Get.arguments ?? '').toString(),
      ),
    ),
    GetPage<dynamic>(
      name: AppRoutes.myListings,
      page: () => const MyListingsPage(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.scanHistory,
      page: () => const ScanHistoryPage(),
    ),
  ];
}
