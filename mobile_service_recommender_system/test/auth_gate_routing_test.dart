import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_service_recommender_system/constants/app_constants.dart';
import 'package:mobile_service_recommender_system/routes/auth_gate.dart';

/// Covers the redirect rules that decide where a signed-in user lands, and who
/// is allowed into each area. A stale gate here is what made signing in look
/// like it did nothing: the router was built once against a guest session, so
/// every protected route bounced back to /login.
void main() {
  const guest = AuthGate();
  const client = AuthGate(
    isAuthenticated: true,
    userRole: AppConstants.roleClient,
  );
  const artisan = AuthGate(
    isAuthenticated: true,
    userRole: AppConstants.roleArtisan,
  );
  const admin = AuthGate(
    isAuthenticated: true,
    userRole: AppConstants.roleAdmin,
  );

  group('signed out', () {
    test('protected routes send you to login', () {
      for (final route in [
        '/client',
        '/artisan',
        '/admin',
        '/settings',
        '/booking/abc',
        '/chat',
        '/notifications',
        '/favorites',
      ]) {
        expect(
          guest.redirectForLocation(route),
          '/login',
          reason: '$route should require signing in',
        );
      }
    });

    test('auth routes and splash are reachable', () {
      for (final route in [
        '/login',
        '/register',
        '/forgot-password',
        '/',
        '/onboarding',
      ]) {
        expect(
          guest.redirectForLocation(route),
          isNull,
          reason: '$route should be open',
        );
      }
    });
  });

  group('signed in — lands on the right home', () {
    test('client', () {
      expect(client.redirectForLocation('/login'), '/client');
      expect(client.redirectForLocation('/'), '/client');
    });
    test('artisan', () {
      expect(artisan.redirectForLocation('/login'), '/artisan');
      expect(artisan.redirectForLocation('/'), '/artisan');
    });
    test('admin', () {
      expect(admin.redirectForLocation('/login'), '/admin');
      expect(admin.redirectForLocation('/'), '/admin');
    });
  });

  group('own area is reachable', () {
    test('client tabs', () {
      for (final route in [
        '/client',
        '/client/search',
        '/client/bookings',
        '/client/chat',
        '/client/profile',
      ]) {
        expect(client.redirectForLocation(route), isNull, reason: route);
      }
    });

    test('artisan sections', () {
      for (final route in [
        '/artisan',
        '/artisan/requests',
        '/artisan/jobs',
        '/artisan/messages',
        '/artisan/profile',
        '/artisan/earnings',
        '/artisan/portfolio',
        '/artisan/bank',
      ]) {
        expect(artisan.redirectForLocation(route), isNull, reason: route);
      }
    });

    test('admin sections', () {
      for (final route in [
        '/admin',
        '/admin/users',
        '/admin/categories',
        '/admin/reports',
        '/admin/settings',
      ]) {
        expect(admin.redirectForLocation(route), isNull, reason: route);
      }
    });

    test('shared routes are open to everyone signed in', () {
      for (final gate in [client, artisan, admin]) {
        for (final route in [
          '/settings',
          '/notifications',
          '/booking/abc',
          '/chat',
          '/chat/xyz',
          '/profile/edit',
          '/map',
        ]) {
          expect(gate.redirectForLocation(route), isNull, reason: route);
        }
      }
    });
  });

  group('cross-role access is blocked', () {
    test('a client cannot open the artisan sections', () {
      for (final route in [
        '/artisan/requests',
        '/artisan/jobs',
        '/artisan/earnings',
        '/artisan/portfolio',
        '/artisan/bank',
        '/artisan/messages',
        '/artisan/profile',
      ]) {
        expect(client.redirectForLocation(route), '/client', reason: route);
      }
    });

    test('but a client can still open a public artisan profile', () {
      expect(
        client.redirectForLocation(
          '/artisan/8f2c1d90-1111-2222-3333-444455556666',
        ),
        isNull,
      );
    });

    test('a client cannot open admin', () {
      expect(client.redirectForLocation('/admin'), '/client');
      expect(client.redirectForLocation('/admin/users'), '/client');
    });

    test('an artisan cannot open the client tabs or admin', () {
      expect(artisan.redirectForLocation('/client'), '/artisan');
      expect(artisan.redirectForLocation('/client/bookings'), '/artisan');
      expect(artisan.redirectForLocation('/admin'), '/artisan');
    });

    test('an admin is kept out of the role areas', () {
      expect(admin.redirectForLocation('/client'), '/admin');
      expect(admin.redirectForLocation('/artisan/jobs'), '/admin');
    });
  });
}
