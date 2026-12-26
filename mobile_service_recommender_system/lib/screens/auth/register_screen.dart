import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/constants/app_constants.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/app_button.dart';
import 'package:mobile_service_recommender_system/widgets/app_text_field.dart';
import 'package:mobile_service_recommender_system/routes/auth_session.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _minPrice = TextEditingController();
  final _maxPrice = TextEditingController();
  String _role = AppConstants.roleClient;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _minPrice.dispose();
    _maxPrice.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    // Never fail silently — a field scrolled out of view used to make the
    // button look dead.
    if (!_formKey.currentState!.validate()) {
      _showMessage('Please check the highlighted fields and try again.');
      return;
    }

    setState(() => _loading = true);
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .register(
            email: _email.text.trim(),
            password: _password.text,
            displayName: _name.text.trim(),
            role: _role,
            phone: _phone.text.trim(),
            minPrice: double.tryParse(_minPrice.text.trim()) ?? 0,
            maxPrice: double.tryParse(_maxPrice.text.trim()) ?? 0,
          );

      if (!mounted) return;
      _showMessage('Welcome to ${AppConstants.appName}, ${user.fullName}!');
      // Set the session before navigating, or the redirect sends the brand new
      // account straight back to /login.
      authSession.update(isAuthenticated: true, userRole: user.role);
      context.go(
        user.role == AppConstants.roleArtisan
            ? AppRoutes.artisanHome
            : AppRoutes.clientHome,
      );
    } catch (e) {
      if (mounted) _showMessage(_friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Turns Supabase's raw errors into something a user can act on.
  String _friendlyError(Object e) {
    // This one is raised by our own sign-up code, not the backend, so it is
    // already the wording we want.
    if (e.toString().contains('confirm your email')) {
      return 'Account created — please confirm your email, then sign in.';
    }
    return AppError.message(e);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Join ArtisanLink', style: AppTextStyles.headlineMedium()),
              const SizedBox(height: 24),
              Text('I am a', style: AppTextStyles.titleSmall()),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: AppConstants.roleClient,
                    label: Text('Client'),
                    icon: Icon(Icons.person_outline),
                  ),
                  ButtonSegment(
                    value: AppConstants.roleArtisan,
                    label: Text('Artisan'),
                    icon: Icon(Icons.handyman_outlined),
                  ),
                ],
                selected: {_role},
                onSelectionChanged: (s) => setState(() => _role = s.first),
              ),
              const SizedBox(height: 24),
              AppTextField(
                controller: _name,
                label: 'Full name',
                validator: (v) => requiredValidator(v, field: 'Name'),
                prefixIcon: const Icon(Icons.person_outline),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _email,
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
                validator: emailValidator,
                prefixIcon: const Icon(Icons.email_outlined),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _phone,
                label: 'Phone (optional)',
                keyboardType: TextInputType.phone,
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
              // Artisans only: shown on the client home so people know what
              // to expect before they book.
              if (_role == AppConstants.roleArtisan) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _minPrice,
                        label: 'Price from (NGN)',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        prefixIcon: const Icon(Icons.payments_outlined),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter your starting price'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        controller: _maxPrice,
                        label: 'Price to (NGN)',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) {
                          final maxV = double.tryParse((v ?? '').trim());
                          final minV =
                              double.tryParse(_minPrice.text.trim()) ?? 0;
                          if (maxV == null) return 'Enter your upper price';
                          if (maxV < minV)
                            return 'Must be above the lower price';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              AppTextField(
                controller: _password,
                label: 'Password',
                obscureText: true,
                validator: passwordValidator,
                prefixIcon: const Icon(Icons.lock_outline),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'Create account',
                isLoading: _loading,
                onPressed: _register,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
