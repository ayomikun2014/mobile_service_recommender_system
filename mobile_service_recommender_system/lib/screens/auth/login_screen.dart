import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/constants/app_constants.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/services/firebase_service.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/app_button.dart';
import 'package:mobile_service_recommender_system/widgets/app_text_field.dart';
import 'package:mobile_service_recommender_system/routes/auth_session.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    // Never fail silently — a field scrolled out of view used to make the
    // button look dead.
    if (!_formKey.currentState!.validate()) {
      _showMessage('Please check the highlighted fields and try again.');
      return;
    }

    setState(() => _loading = true);
    try {
      final user = await ref.read(authRepositoryProvider).login(
            email: _email.text.trim(),
            password: _password.text,
          );

      if (!mounted) return;

      // An admin can suspend an account; don't let it straight in.
      if (!user.isActive) {
        _showMessage(
            'Your account has been suspended. Please contact support.');
        await ref.read(authRepositoryProvider).logout();
        return;
      }

      _showMessage('Welcome back, ${user.fullName}!');
      // Set the session before navigating, so the redirect does not bounce us
      // back to /login while the auth stream is still catching up.
      authSession.update(isAuthenticated: true, userRole: user.role);
      context.go(_homeFor(user.role));
    } catch (e) {
      if (mounted) _showMessage(_friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _homeFor(String role) {
    switch (role) {
      case AppConstants.roleAdmin:
        return AppRoutes.adminHome;
      case AppConstants.roleArtisan:
        return AppRoutes.artisanHome;
      default:
        return AppRoutes.clientHome;
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Turns Supabase's raw errors into something a user can act on.
  /// Everything not special-cased here goes through the shared translator,
  /// which covers network, timeout, database and storage failures too. The
  /// fallback used to be the raw error text.
  String _friendlyError(Object e) => AppError.message(e);

  @override
  Widget build(BuildContext context) {
    final demoMode = FirebaseService.isDemoMode;
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Welcome back', style: AppTextStyles.headlineMedium()),
              const SizedBox(height: 8),
              Text(
                'Sign in to ${AppConstants.appName}',
                style: AppTextStyles.bodyMedium(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              if (demoMode)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Running in demo mode',
                    style: AppTextStyles.caption(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              const SizedBox(height: 32),
              AppTextField(
                controller: _email,
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: emailValidator,
                prefixIcon: const Icon(Icons.email_outlined),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _password,
                label: 'Password',
                obscureText: _obscure,
                validator: passwordValidator,
                autofillHints: const [AutofillHints.password],
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.push(AppRoutes.forgotPassword),
                  child: const Text('Forgot password?'),
                ),
              ),
              const SizedBox(height: 8),
              AppButton(
                label: 'Sign in',
                isLoading: _loading,
                onPressed: _login,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account?"),
                  TextButton(
                    onPressed: () => context.push(AppRoutes.register),
                    child: const Text('Register'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
