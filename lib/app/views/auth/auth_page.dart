import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../../services/revora_api_client.dart';
import 'widgets/auth_form_field.dart';
import 'widgets/auth_header.dart';
import 'widgets/auth_mode_switcher.dart';

/// Combined Login (`Masuk`) and Registration (`Daftar`) GetX MVC view.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  AuthController get _controller => Get.find<AuthController>();

  final GlobalKey<FormState> _loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _registerFormKey = GlobalKey<FormState>();

  final TextEditingController _loginEmailController = TextEditingController();
  final TextEditingController _loginPasswordController =
      TextEditingController();

  final TextEditingController _registerNameController = TextEditingController();
  final TextEditingController _registerEmailController =
      TextEditingController();
  final TextEditingController _registerPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _registerNameController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email wajib diisi';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Masukkan format email yang valid';
    }
    return null;
  }

  String? _validateName(String? value) {
    if ((value?.trim() ?? '').isEmpty) {
      return 'Nama lengkap wajib diisi';
    }
    return null;
  }

  String? _validateLoginPassword(String? value) {
    if ((value ?? '').isEmpty) {
      return 'Kata sandi wajib diisi';
    }
    return null;
  }

  String? _validateRegisterPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Kata sandi wajib diisi';
    }
    if (password.length < 8) {
      return 'Kata sandi minimal 8 karakter';
    }
    return null;
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submitAuth(Future<void> Function() action) async {
    try {
      await action();
    } on ApiServerException catch (e) {
      if (mounted) {
        _showSnackBar(e.message);
      }
    } on ApiConnectionException catch (e) {
      if (mounted) {
        _showSnackBar(e.message);
      }
    }
  }

  Future<void> _handleLoginSubmit() async {
    if (_controller.isSubmitting.value ||
        !(_loginFormKey.currentState?.validate() ?? false)) {
      return;
    }
    await _submitAuth(
      () => _controller.loginRemote(
        email: _loginEmailController.text,
        password: _loginPasswordController.text,
      ),
    );
  }

  Future<void> _handleRegisterSubmit() async {
    if (_controller.isSubmitting.value ||
        !(_registerFormKey.currentState?.validate() ?? false)) {
      return;
    }
    await _submitAuth(
      () => _controller.registerRemote(
        name: _registerNameController.text,
        email: _registerEmailController.text,
        password: _registerPasswordController.text,
      ),
    );
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetController = TextEditingController(
      text: _loginEmailController.text.trim(),
    );
    final resetFormKey = GlobalKey<FormState>();

    final submittedEmail = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Reset Kata Sandi',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.authOnSurface,
            ),
          ),
          content: Form(
            key: resetFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Masukkan email akun Anda untuk menerima tautan pengaturan ulang kata sandi.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.authOnSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                AuthFormField(
                  label: 'Email',
                  controller: resetController,
                  hintText: 'nama@email.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Batal',
                style: TextStyle(color: AppColors.authOnSurfaceVariant),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.authPrimary,
                shape: const StadiumBorder(),
              ),
              onPressed: () {
                if (resetFormKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(resetController.text.trim());
                }
              },
              child: const Text('Kirim Tautan'),
            ),
          ],
        );
      },
    );

    resetController.dispose();

    if (submittedEmail != null && mounted) {
      _showSnackBar('Tautan reset kata sandi dikirim ke $submittedEmail.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.authSurface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 390),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const AuthHeader(),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.authOutlineVariant.withValues(
                          alpha: 0.6,
                        ),
                      ),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x0D000000),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Obx(
                      () => Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          AuthModeSwitcher(
                            selectedMode: _controller.mode.value,
                            onModeChanged: _controller.switchMode,
                          ),
                          const SizedBox(height: 16),
                          if (_controller.isLoginMode)
                            _buildLoginForm()
                          else
                            _buildRegisterForm(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AuthFormField(
            key: const ValueKey<String>('login-email-field'),
            label: 'Email',
            controller: _loginEmailController,
            hintText: 'nama@email.com',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.email],
            validator: _validateEmail,
          ),
          const SizedBox(height: 16),
          AuthFormField(
            key: const ValueKey<String>('login-password-field'),
            label: 'Kata sandi',
            controller: _loginPasswordController,
            hintText: 'Masukkan kata sandi',
            obscureText: _controller.obscureLoginPassword.value,
            onToggleObscure: _controller.toggleLoginPasswordVisibility,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.password],
            validator: _validateLoginPassword,
            onFieldSubmitted: (_) => _handleLoginSubmit(),
            trailingLabelWidget: InkWell(
              onTap: _showForgotPasswordDialog,
              borderRadius: BorderRadius.circular(6),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                child: Text(
                  'Lupa sandi?',
                  style: TextStyle(
                    fontSize: 11,
                    height: 14 / 11,
                    letterSpacing: 0.3,
                    fontWeight: FontWeight.w600,
                    color: AppColors.authPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _PrimaryAuthButton(
            label: 'Masuk ke Akun',
            onPressed: _handleLoginSubmit,
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterForm() {
    return Form(
      key: _registerFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AuthFormField(
            key: const ValueKey<String>('register-name-field'),
            label: 'Nama lengkap',
            controller: _registerNameController,
            hintText: 'Contoh: Feryanto Pratama',
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.name],
            validator: _validateName,
          ),
          const SizedBox(height: 16),
          AuthFormField(
            key: const ValueKey<String>('register-email-field'),
            label: 'Email',
            controller: _registerEmailController,
            hintText: 'nama@email.com',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.email],
            validator: _validateEmail,
          ),
          const SizedBox(height: 16),
          AuthFormField(
            key: const ValueKey<String>('register-password-field'),
            label: 'Kata sandi',
            controller: _registerPasswordController,
            hintText: 'Minimal 8 karakter',
            obscureText: _controller.obscureRegisterPassword.value,
            onToggleObscure: _controller.toggleRegisterPasswordVisibility,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.newPassword],
            validator: _validateRegisterPassword,
            onFieldSubmitted: (_) => _handleRegisterSubmit(),
          ),
          const SizedBox(height: 20),
          _PrimaryAuthButton(
            label: 'Buat Akun Baru',
            onPressed: _handleRegisterSubmit,
          ),
        ],
      ),
    );
  }
}

class _PrimaryAuthButton extends StatelessWidget {
  const _PrimaryAuthButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed)) {
            return AppColors.authPrimaryHover;
          }
          return AppColors.authPrimary;
        }),
        foregroundColor: const WidgetStatePropertyAll<Color>(Colors.white),
        elevation: const WidgetStatePropertyAll<double>(1),
        padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
        shape: const WidgetStatePropertyAll<OutlinedBorder>(StadiumBorder()),
        textStyle: const WidgetStatePropertyAll<TextStyle>(
          TextStyle(
            fontSize: 14,
            height: 18 / 14,
            letterSpacing: 0.1,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      child: Text(label),
    );
  }
}
