import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/main_shell/views/main_shell_page.dart';

/// Root widget for the Revora marketplace application.
class RevoraApp extends StatelessWidget {
  const RevoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MainShellPage(),
    );
  }
}
