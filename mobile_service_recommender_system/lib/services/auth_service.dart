import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_constants.dart';
import '../models/user_model.dart';
import 'demo_data.dart';
import 'supabase_service.dart';

class AuthService {
  AuthService({SupabaseClient? client})
    : _client =
          client ??
          (SupabaseService.isDemoMode ? null : Supabase.instance.client);

  final SupabaseClient? _client;

  User? get currentSupabaseUser =>
      SupabaseService.isDemoMode ? null : _client?.auth.currentUser;

  Stream<AuthState> get authStateChanges {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      return const Stream.empty();
    }
    return client.auth.onAuthStateChange;
  }

  final StreamController<UserModel?> _demoAuthController =
      StreamController<UserModel?>.broadcast();

  UserModel? _demoUser;

  Stream<UserModel?> get demoUserStream => _demoAuthController.stream;

  UserModel? get demoUser => _demoUser;

  Future<UserModel> register({
    required String email,
    required String password,
    required String displayName,
    required String role,
    String phone = '',
    double minPrice = 0,
    double maxPrice = 0,
  }) async {
    final now = DateTime.now();
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoUser = UserModel(
        uid: 'demo_${email.hashCode}',
        email: email,
        fullName: displayName,
        phone: phone,
        role: role,
        createdAt: now,
        updatedAt: now,
        isEmailVerified: true,
      );
      _demoAuthController.add(_demoUser);
      return _demoUser!;
    }

    final AuthResponse res = await client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        'full_name': displayName,
        'display_name': displayName,
        'phone': phone,
        'role': role,
      },
    );

    final user = res.user;
    if (user == null) {
      throw Exception('We could not create your account. Please try again.');
    }
    if (res.session == null) {
      // Nothing downstream can write without a session, and the caller needs
      // to know rather than landing on an empty home screen.
      throw Exception(
        'Account created — please confirm your email, then sign in.',
      );
    }

    final userModel = UserModel(
      uid: user.id,
      email: email.trim(),
      fullName: displayName,
      phone: phone,
      role: role,
      createdAt: now,
      updatedAt: now,
      isEmailVerified: user.emailConfirmedAt != null,
    );

    try {
      await client.from('users').upsert(userModel.toMap());
    } catch (e) {
      debugPrint('User profile insert error: $e');
    }

    // Create the role-specific profile row too. Without this an artisan never
    // appears in listings and a client has no profile record — the companion
    // ArtisanHub app creates both at sign-up and reads them everywhere.
    try {
      if (role == AppConstants.roleArtisan) {
        await client.from('artisans').upsert({
          'id': user.id,
          'email': email.trim(),
          'full_name': displayName,
          'phone': phone,
          'business_name': displayName,
          // Captured at sign-up so the artisan shows a price on the client
          // home immediately, instead of "Price on request".
          'min_price': minPrice,
          'max_price': maxPrice,
          'status': AppConstants.artisanStatusPending,
          'is_available': true,
          'is_verified': false,
          'rating_avg': 0,
          'rating_count': 0,
          'total_bookings': 0,
          'completed_bookings': 0,
          'total_earnings': 0,
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
        });
      } else if (role == AppConstants.roleClient) {
        await client.from('clients').upsert({
          'id': user.id,
          'email': email.trim(),
          'full_name': displayName,
          'phone': phone,
          'total_bookings': 0,
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
        });
      }
    } catch (e) {
      debugPrint('Role profile insert error: $e');
    }

    return userModel;
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      if (email.contains('admin')) {
        _demoUser = DemoData.demoAdminUser.copyWith(email: email);
      } else if (email.contains('artisan')) {
        _demoUser = DemoData.demoArtisanUser.copyWith(email: email);
      } else {
        _demoUser = DemoData.demoClientUser.copyWith(email: email);
      }
      _demoAuthController.add(_demoUser);
      return _demoUser!;
    }

    final AuthResponse res = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    final user = res.user;
    if (user == null) {
      throw Exception('We could not sign you in. Please try again.');
    }

    final now = DateTime.now();

    try {
      final profileSnap = await client
          .from('users')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (profileSnap != null) {
        return UserModel.fromMap(profileSnap, id: user.id);
      }
    } catch (e) {
      debugPrint('Error fetching profile on login: $e');
    }

    return UserModel(
      uid: user.id,
      email: user.email ?? email,
      fullName: user.userMetadata?['full_name'] ?? '',
      photoUrl: user.userMetadata?['avatar_url'],
      role: user.userMetadata?['role'] ?? AppConstants.roleClient,
      createdAt: now,
      updatedAt: now,
      isEmailVerified: user.emailConfirmedAt != null,
    );
  }

  Future<void> logout() async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoUser = null;
      _demoAuthController.add(null);
      return;
    }
    await client.auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) return;
    await client.auth.resetPasswordForEmail(email);
  }

  Future<void> sendEmailVerification() async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) return;
    final email = client.auth.currentUser?.email;
    if (email != null) {
      await client.auth.resend(type: OtpType.signup, email: email);
    }
  }

  Future<UserModel?> googleSignIn() async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoUser = DemoData.demoClientUser;
      _demoAuthController.add(_demoUser);
      return _demoUser;
    }

    try {
      await client.auth.signInWithOAuth(OAuthProvider.google);
      final user = client.auth.currentUser;
      if (user == null) return null;

      final now = DateTime.now();
      return UserModel(
        uid: user.id,
        email: user.email ?? '',
        fullName: user.userMetadata?['full_name'] ?? '',
        photoUrl: user.userMetadata?['avatar_url'],
        role: AppConstants.roleClient,
        createdAt: now,
        updatedAt: now,
        isEmailVerified: user.emailConfirmedAt != null,
      );
    } catch (e, st) {
      debugPrint('Google sign-in failed: $e\n$st');
      return null;
    }
  }

  Future<void> deleteAccount() async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoUser = null;
      _demoAuthController.add(null);
      return;
    }
    final uid = client.auth.currentUser?.id;
    if (uid != null) {
      await client.from('users').delete().eq('id', uid);
    }
    await client.auth.signOut();
  }

  void dispose() {
    _demoAuthController.close();
  }
}
