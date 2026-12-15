import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/bindings/app_binding.dart';
import 'app/controllers/auth_controller.dart';
import 'app/models/auth_user.dart';
import 'app/routes/app_pages.dart';
import 'app/services/revora_api_client.dart';
import 'app/views/auth/auth_page.dart';
import 'app/views/main_shell/main_shell_page.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';

/// Root widget configuring GetMaterialApp, GetX Bindings, and MVC routes.
class RevoraApp extends StatefulWidget {
  const RevoraApp({
    super.key,
    this.initialUser,
    this.apiClient,
  });

  final AuthUser? initialUser;
  final RevoraApiClient? apiClient;

  @override
  State<RevoraApp> createState() => _RevoraAppState();
}

class _RevoraAppState extends State<RevoraApp> {
  @override
  void initState() {
    super.initState();
    Get.reset();
    AppBinding(
      initialUser: widget.initialUser,
      apiClient: widget.apiClient,
    ).dependencies();
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      getPages: AppPages.pages,
      home: Obx(
        () => authController.isAuthenticated
            ? const MainShellPage()
            : const AuthPage(),
      ),
    );
  }
}
