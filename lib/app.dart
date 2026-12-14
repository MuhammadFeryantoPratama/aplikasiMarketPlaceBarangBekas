import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/view_models/auth_view_model.dart';
import 'features/auth/views/auth_page.dart';
import 'features/main_shell/views/main_shell_page.dart';

/// Root widget for the Revora marketplace application.
class RevoraApp extends StatefulWidget {
  const RevoraApp({
    super.key,
    this.initialUser,
  });

  final AuthUser? initialUser;

  @override
  State<RevoraApp> createState() => _RevoraAppState();
}

class _RevoraAppState extends State<RevoraApp> {
  AuthUser? _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.initialUser;
  }

  void _handleAuthenticated(AuthUser user) {
    setState(() {
      _currentUser = user;
    });
  }

  void _handleUserUpdated(AuthUser updatedUser) {
    setState(() {
      _currentUser = updatedUser;
    });
  }

  void _handleLogout() {
    setState(() {
      _currentUser = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: _currentUser == null
          ? AuthPage(onAuthenticated: _handleAuthenticated)
          : MainShellPage(
              currentUser: _currentUser,
              onUserUpdated: _handleUserUpdated,
              onLogout: _handleLogout,
            ),
    );
  }
}
