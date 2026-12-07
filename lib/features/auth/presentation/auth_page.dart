import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../application/auth_providers.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isCreatingAccount = false;
  bool _isSubmitting = false;
  String? _message;
  bool _isError = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = CupertinoTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final foreground = isDark ? AppColors.darkInk : AppColors.ink;
    final muted = isDark ? const Color(0xFFAAA9A3) : AppColors.muted;
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;
    final border = isDark ? AppColors.darkBorder : AppColors.border;

    return CupertinoPageScaffold(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(26, 36, 26, 28),
          children: [
            Text(
              'Nourish',
              style: TextStyle(
                color: foreground,
                fontSize: 26,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.9,
              ),
            ),
            const SizedBox(height: 52),
            Text(
              _isCreatingAccount ? strings.createAccount : strings.signIn,
              style: TextStyle(
                color: foreground,
                fontSize: 32,
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              strings.foundation,
              style: TextStyle(color: muted, fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 32),
            if (!AppConfig.isSupabaseConfigured)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.authNotConfigured,
                      style: TextStyle(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      strings.authConfigHint,
                      style: TextStyle(color: muted, height: 1.5),
                    ),
                  ],
                ),
              )
            else ...[
              _AuthField(
                controller: _emailController,
                placeholder: strings.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _AuthField(
                controller: _passwordController,
                placeholder: strings.password,
                obscureText: true,
                textInputAction: TextInputAction.done,
                isDark: isDark,
                onSubmitted: (_) => _submit(strings),
              ),
              if (_message != null) ...[
                const SizedBox(height: 16),
                Text(
                  _message!,
                  style: TextStyle(
                    color: _isError ? const Color(0xFFB54747) : muted,
                    height: 1.45,
                    fontSize: 13,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: CupertinoButton.filled(
                  onPressed: _isSubmitting ? null : () => _submit(strings),
                  child: _isSubmitting
                      ? const CupertinoActivityIndicator()
                      : Text(
                          _isCreatingAccount
                              ? strings.createAccount
                              : strings.signIn,
                        ),
                ),
              ),
              const SizedBox(height: 10),
              CupertinoButton(
                onPressed: _isSubmitting
                    ? null
                    : () {
                        setState(() {
                          _isCreatingAccount = !_isCreatingAccount;
                          _message = null;
                        });
                      },
                child: Text(
                  _isCreatingAccount
                      ? strings.switchToSignIn
                      : strings.switchToSignUp,
                  style: TextStyle(color: muted, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _submit(AppLocalizations strings) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (!email.contains('@') || !email.contains('.')) {
      setState(() {
        _message = strings.emailRequired;
        _isError = true;
      });
      return;
    }

    if (password.length < 8) {
      setState(() {
        _message = strings.passwordTooShort;
        _isError = true;
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _message = null;
      _isError = false;
    });

    try {
      final repository = ref.read(authRepositoryProvider);
      if (_isCreatingAccount) {
        final response = await repository.signUp(
          email: email,
          password: password,
        );
        if (!mounted) return;

        if (response.session == null) {
          setState(() {
            _isCreatingAccount = false;
            _message = strings.authSuccess;
            _isError = false;
          });
        } else {
          context.go('/home');
        }
      } else {
        await repository.signIn(email: email, password: password);
        if (!mounted) return;
        context.go('/home');
      }
    } on AuthException {
      if (!mounted) return;
      setState(() {
        _message = strings.authFailure;
        _isError = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _message = strings.authFailure;
        _isError = true;
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}

class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.controller,
    required this.placeholder,
    required this.isDark,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String placeholder;
  final bool isDark;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final foreground = isDark ? AppColors.darkInk : AppColors.ink;
    final muted = isDark ? const Color(0xFFAAA9A3) : AppColors.muted;
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;
    final border = isDark ? AppColors.darkBorder : AppColors.border;

    return CupertinoTextField(
      controller: controller,
      placeholder: placeholder,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      autocorrect: false,
      enableSuggestions: !obscureText,
      onSubmitted: onSubmitted,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      style: TextStyle(color: foreground, fontSize: 15),
      placeholderStyle: TextStyle(color: muted, fontSize: 14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
    );
  }
}
