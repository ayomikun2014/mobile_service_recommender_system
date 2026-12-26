import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_constants.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/supabase_service.dart';
import '../utils/error_messages.dart';

class AuthRepository {
  AuthRepository(this._authService);

  final AuthService _authService;

  Stream<UserModel?> watchAuthUser() {
    if (SupabaseService.isDemoMode) {
      return _authService.demoUserStream;
    }
    return _authService.authStateChanges
        // Supabase refreshes the access token on a background timer. Offline,
        // that pushes an AuthRetryableFetchException into this stream — an
        // error here would flip the auth state to "signed out" and bounce the
        // user to the login screen over a dropped connection. Drop it and keep
        // whatever the last known session was.
        .handleError(
          (Object e) => debugPrint('Ignoring transient auth stream error: $e'),
          test: AppError.isTransient,
        )
        .asyncMap((AuthState state) async {
          final user = state.session?.user;
          if (user == null) return null;

          // Prefer the `users` row — it is the authoritative record for role and
          // suspension, both of which an admin can change after sign-up. Signup
          // metadata would go stale.
          try {
            final row = await Supabase.instance.client
                .from('users')
                .select()
                .eq('id', user.id)
                .maybeSingle();
            if (row != null) return UserModel.fromMap(row, id: user.id);
          } catch (_) {
            // Fall through to the metadata-based model below.
          }

          final now = DateTime.now();
          return UserModel(
            uid: user.id,
            email: user.email ?? '',
            fullName: user.userMetadata?['full_name'] ?? '',
            photoUrl: user.userMetadata?['avatar_url'],
            role: user.userMetadata?['role'] ?? AppConstants.roleClient,
            createdAt: now,
            updatedAt: now,
            isEmailVerified: user.emailConfirmedAt != null,
          );
        });
  }

  UserModel? get currentDemoUser => _authService.demoUser;

  Future<UserModel> register({
    required String email,
    required String password,
    required String displayName,
    required String role,
    String phone = '',
    double minPrice = 0,
    double maxPrice = 0,
  }) => _authService.register(
    email: email,
    password: password,
    displayName: displayName,
    role: role,
    phone: phone,
    minPrice: minPrice,
    maxPrice: maxPrice,
  );

  Future<UserModel> login({required String email, required String password}) =>
      _authService.login(email: email, password: password);

  Future<void> logout() => _authService.logout();

  Future<void> resetPassword(String email) => _authService.resetPassword(email);

  Future<void> sendEmailVerification() => _authService.sendEmailVerification();

  Future<UserModel?> googleSignIn() => _authService.googleSignIn();

  Future<void> deleteAccount() => _authService.deleteAccount();
}
