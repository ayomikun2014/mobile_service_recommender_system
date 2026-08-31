import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/artisan_model.dart';
import '../models/user_model.dart';
import '../routes/auth_session.dart';
import 'artisan_provider.dart';
import 'core_providers.dart';

export 'ui_providers.dart';

final authStateProvider = StreamProvider<UserModel?>((ref) {
  return ref.watch(authRepositoryProvider).watchAuthUser();
});

final authControllerLoadingProvider = StateProvider<bool>((ref) => false);

final authErrorProvider = StateProvider<String?>((ref) => null);

/// Approved artisans from the shared backend.
///
/// This previously returned a hardcoded demo catalogue, so the browse and
/// search screens never showed real artisans.
final artisansProvider = Provider<List<ArtisanModel>>((ref) {
  return ref.watch(artisanListProvider).valueOrNull ?? const [];
});

/// Mirrors the auth stream into the router's session holder, so redirects
/// follow sign-in and sign-out. Watched once from the app root.
final routerSessionProvider = Provider<void>((ref) {
  // Only a confirmed "no user" clears the session. A loading tick and a
  // network error both have a null `.value` too, and treating either as a
  // sign-out threw the user back to the login screen — right after signing in,
  // while the stream was still catching up, or the moment the device dropped
  // its connection and the Supabase token refresh failed.
  ref.watch(authStateProvider).whenData((user) {
    if (user == null) {
      authSession.clear();
    } else {
      authSession.update(isAuthenticated: true, userRole: user.role);
    }
  });
});
