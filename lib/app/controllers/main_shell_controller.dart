import 'dart:async';

import 'package:get/get.dart';

import 'auth_controller.dart';
import 'cart_controller.dart';
import 'chat_controller.dart';
import 'home_controller.dart';
import 'ml_scan_controller.dart';
import 'orders_controller.dart';

/// GetX MVC controller governing the 5-tab navigation shell and backend sync.
class MainShellController extends GetxController {
  final RxInt currentIndex = 0.obs;
  String? _lastSyncedToken;

  @override
  void onInit() {
    super.onInit();
    final auth = Get.find<AuthController>();
    final home = Get.find<HomeController>();

    ever(auth.currentUser, (user) {
      if (user != null) {
        if (user.city.isNotEmpty) {
          home.selectCity(user.city);
        }
        final token = user.accessToken;
        if (token != null && token.isNotEmpty && token != _lastSyncedToken) {
          _lastSyncedToken = token;
          Get.find<ChatController>().resetForLogout();
          Get.find<CartController>().clearLocal();
          Get.find<OrdersController>().resetForLogout();
          unawaited(syncAllFromBackend());
        }
      } else {
        _lastSyncedToken = null;
        currentIndex.value = 0;
        Get.find<ChatController>().resetForLogout();
        Get.find<CartController>().clearLocal();
        Get.find<OrdersController>().resetForLogout();
        Get.find<MlScanController>().history.clear();
      }
    });

    final initialUser = auth.currentUser.value;
    if (initialUser != null) {
      if (initialUser.city.isNotEmpty) {
        home.selectCity(initialUser.city);
      }
      final token = initialUser.accessToken;
      if (token != null && token.isNotEmpty && token != _lastSyncedToken) {
        _lastSyncedToken = token;
        unawaited(syncAllFromBackend());
      }
    }
  }

  void selectTab(int index) {
    currentIndex.value = index;
    if (index == 3) {
      final user = Get.find<AuthController>().currentUser.value;
      if (user != null && (user.accessToken?.isNotEmpty ?? false)) {
        unawaited(Get.find<ChatController>().syncFromApi(currentUserId: user.id));
      }
    }
  }

  Future<void> syncAllFromBackend() async {
    final userId = Get.find<AuthController>().currentUser.value?.id;
    await Future.wait<void>(<Future<void>>[
      Get.find<HomeController>().syncFromApi(currentUserId: userId),
      Get.find<CartController>().syncFromApi(),
      Get.find<ChatController>().syncFromApi(currentUserId: userId),
      Get.find<OrdersController>().syncFromApi(),
      Get.find<MlScanController>().syncFromApi(),
    ]);
  }
}
