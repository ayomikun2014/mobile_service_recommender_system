/// Global application constants for ArtisanLink.
class AppConstants {
  AppConstants._();

  static const String appName = 'ArtisanLink';
  static const String appTagline =
      'Find trusted artisans near you, intelligently.';
  static const String version = '1.0.0';

  static const double defaultRadius = 16;
  static const Duration shortAnimation = Duration(milliseconds: 250);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration splashDuration = Duration(seconds: 2);

  static const int pageSize = 20;
  static const double maxNearbyDistanceKm = 50;

  /// Content-based recommendation factor weights (must sum to 1.0).
  static const double weightCategory = 0.25;
  static const double weightDistance = 0.20;
  static const double weightRating = 0.20;
  static const double weightPrice = 0.10;
  static const double weightAvailability = 0.10;
  static const double weightPopularity = 0.10;
  static const double weightPreference = 0.05;

  static const String prefsOnboardingDone = 'onboarding_done';
  static const String prefsThemeMode = 'theme_mode';
  static const String prefsRecentSearches = 'recent_searches';
  static const String hiveBoxApp = 'artisanlink_app';

  /// Values written to the shared `bookings.status` column. They must match
  /// the companion ArtisanHub app exactly — it writes `in_progress`, so a job
  /// started here as `inProgress` would have shown as an unrecognised status
  /// there. `rescheduled` is a status ArtisanHub can put a shared booking in.
  static const List<String> bookingStatuses = [
    bookingStatusPending,
    bookingStatusAccepted,
    bookingStatusInProgress,
    bookingStatusCompleted,
    bookingStatusCancelled,
    bookingStatusRejected,
    bookingStatusRescheduled,
  ];

  static const String roleClient = 'client';
  static const String roleArtisan = 'artisan';
  static const String roleAdmin = 'admin';

  static const String artisanStatusPending = 'pending';
  static const String artisanStatusApproved = 'approved';
  static const String artisanStatusSuspended = 'suspended';
  static const String artisanStatusRejected = 'rejected';

  static const String bookingStatusPending = 'pending';
  static const String bookingStatusAccepted = 'accepted';
  static const String bookingStatusInProgress = 'in_progress';
  static const String bookingStatusCompleted = 'completed';
  static const String bookingStatusCancelled = 'cancelled';
  static const String bookingStatusRejected = 'rejected';
  static const String bookingStatusRescheduled = 'rescheduled';

  static const double defaultSearchRadiusKm = 15.0;

  /// Default map centre (Lagos, Nigeria) when GPS is unavailable.
  static const double defaultLatitude = 6.5244;
  static const double defaultLongitude = 3.3792;
}
