import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import '../services/firebase_service.dart';
import '../providers/auth_provider.dart';
import '../providers/core_providers.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';

class AuthController {
  AuthController(this._ref);

  final Ref _ref;

  Future<UserModel> register({
    required String email,
    required String password,
    required String displayName,
    required String role,
  }) async {
    _ref.read(authControllerLoadingProvider.notifier).state = true;
    _ref.read(authErrorProvider.notifier).state = null;
    try {
      final user = await _ref
          .read(authRepositoryProvider)
          .register(
            email: email,
            password: password,
            displayName: displayName,
            role: role,
          );
      await _ref.read(userRepositoryProvider).create(user);
      return user;
    } catch (e) {
      _ref.read(authErrorProvider.notifier).state = AppError.message(e);
      rethrow;
    } finally {
      _ref.read(authControllerLoadingProvider.notifier).state = false;
    }
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    _ref.read(authControllerLoadingProvider.notifier).state = true;
    _ref.read(authErrorProvider.notifier).state = null;
    try {
      return await _ref
          .read(authRepositoryProvider)
          .login(email: email, password: password);
    } catch (e) {
      _ref.read(authErrorProvider.notifier).state = AppError.message(e);
      rethrow;
    } finally {
      _ref.read(authControllerLoadingProvider.notifier).state = false;
    }
  }

  Future<void> logout() => _ref.read(authRepositoryProvider).logout();

  Future<void> resetPassword(String email) =>
      _ref.read(authRepositoryProvider).resetPassword(email);

  Future<UserModel?> signInWithGoogle() =>
      _ref.read(authRepositoryProvider).googleSignIn();

  Future<void> persistFcmToken(String userId) async {
    final notificationService = _ref.read(notificationServiceProvider);
    await notificationService.initialize();
    await notificationService.saveToken(
      userId,
      (token) =>
          _ref.read(userRepositoryProvider).updateFcmToken(userId, token),
    );
  }
}

final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController(ref);
});

/// Ensures demo mode is initialized before auth-dependent UI.
final firebaseBootstrapProvider = FutureProvider<bool>((ref) async {
  return FirebaseService.initialize();
});
