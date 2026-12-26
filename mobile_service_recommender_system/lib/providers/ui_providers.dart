import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/artisan_model.dart';
import '../models/booking_model.dart';
import '../models/category_model.dart';
import 'artisan_provider.dart';
import 'auth_provider.dart';
import 'booking_provider.dart';
import 'category_provider.dart';

/// Convenience providers the screens read from.
///
/// These used to return hardcoded `DemoData`, which is why the app looked
/// populated but never showed anything real. They now resolve against the
/// shared Supabase backend, so what's here is the same data the companion
/// ArtisanHub app sees.

/// Bookings belonging to the signed-in user, in whichever role they hold.
final bookingsProvider = Provider<List<BookingModel>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null || user.uid.isEmpty) return const [];
  final bookings =
      ref
          .watch(bookingsForUserProvider((userId: user.uid, role: user.role)))
          .valueOrNull ??
      const <BookingModel>[];

  // Newest first. The Supabase stream returns rows in no meaningful order, so
  // every list built from this used to bury the booking a user had just made
  // somewhere in the middle.
  return [...bookings]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
});

/// Completed jobs whose payment has not settled yet.
///
/// Both sides need these: the client still owes, and the artisan is still
/// waiting to be paid. They stay in their status list too — this is the
/// action-shaped view of the same rows.
final unsettledBookingsProvider = Provider<List<BookingModel>>((ref) {
  return ref
      .watch(bookingsProvider)
      .where((b) => b.awaitsPaymentSettlement)
      .toList();
});

/// Badge count for the unpaid tab.
final unsettledBookingCountProvider = Provider<int>(
  (ref) => ref.watch(unsettledBookingsProvider).length,
);

/// [bookingsProvider] with the loading state intact, for screens that would
/// otherwise present an in-flight empty list as a real count of zero.
final bookingsAsyncProvider = Provider<AsyncValue<List<BookingModel>>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null || user.uid.isEmpty) {
    return const AsyncValue<List<BookingModel>>.data([]);
  }
  return ref.watch(
    bookingsForUserProvider((userId: user.uid, role: user.role)),
  );
});

final bookingByIdProvider = Provider.family<BookingModel?, String>((ref, id) {
  for (final b in ref.watch(bookingsProvider)) {
    if (b.id == id) return b;
  }
  return null;
});

/// Approved artisans available to browse.
final artisansListProvider = Provider<List<ArtisanModel>>((ref) {
  return ref.watch(artisanListProvider).valueOrNull ?? const [];
});

final artisanByIdProvider = Provider.family<ArtisanModel?, String>((ref, id) {
  // Prefer the already-loaded list so this stays synchronous for widgets that
  // read it during build; fall back to a direct fetch.
  for (final a in ref.watch(artisansListProvider)) {
    if (a.userId == id) return a;
  }
  return ref.watch(artisanDetailProvider(id)).valueOrNull;
});

/// Service categories, seeded on first read.
final demoCategoriesListProvider = Provider<List<CategoryModel>>((ref) {
  return ref.watch(categoriesProvider).valueOrNull ?? const [];
});
