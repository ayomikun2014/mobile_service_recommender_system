import 'package:mobile_service_recommender_system/constants/app_constants.dart';

/// Placeholder auth/session gate for GoRouter redirects.
/// Wire to Firebase Auth + user profile (e.g. Riverpod) when available.
class AuthGate {
  const AuthGate({
    this.isAuthenticated = false,
    this.hasCompletedOnboarding = true,
    this.userRole,
  });

  final bool isAuthenticated;
  final bool hasCompletedOnboarding;
  final String? userRole;

  String? redirectForLocation(String location) {
    final isSplash = location == '/';
    final isOnboarding = location.startsWith('/onboarding');
    final isAuthRoute = _isAuthRoute(location);

    if (!hasCompletedOnboarding && !isOnboarding && !isSplash) {
      return '/onboarding';
    }

    if (!isAuthenticated) {
      if (isAuthRoute || isSplash || isOnboarding) return null;
      return '/login';
    }

    if (isAuthRoute || isSplash || isOnboarding) {
      return _homeForRole(userRole);
    }

    final home = _homeForRole(userRole);
    if (location.startsWith('/client') && userRole != AppConstants.roleClient) {
      return home;
    }
    // /artisan/<id> is a public artisan profile any client may open, but the
    // artisan's own sections are not. The old check exempted anything
    // containing '/artisan/', which let clients walk straight into
    // /artisan/jobs and the rest.
    if (location.startsWith('/artisan') &&
        userRole != AppConstants.roleArtisan &&
        _isArtisanOwnArea(location)) {
      return home;
    }
    if (location.startsWith('/admin') && userRole != AppConstants.roleAdmin) {
      return home;
    }

    return null;
  }

  static const Set<String> _artisanSections = {
    'requests',
    'jobs',
    'messages',
    'profile',
    'earnings',
    'portfolio',
    'bank',
  };

  static bool _isArtisanOwnArea(String location) {
    final segments = location.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.length == 1) return true; // exactly /artisan
    return _artisanSections.contains(segments[1]);
  }

  static bool _isAuthRoute(String location) {
    return location.startsWith('/login') ||
        location.startsWith('/register') ||
        location.startsWith('/forgot-password');
  }

  static String _homeForRole(String? role) {
    switch (role) {
      case AppConstants.roleArtisan:
        return '/artisan';
      case AppConstants.roleAdmin:
        return '/admin';
      case AppConstants.roleClient:
      default:
        return '/client';
    }
  }
}
