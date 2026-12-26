import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_constants.dart';
import '../models/booking_model.dart';
import 'auth_provider.dart';
import 'core_providers.dart';

final bookingsForUserProvider =
    StreamProvider.family<List<BookingModel>, ({String userId, String role})>((
      ref,
      params,
    ) {
      return ref
          .watch(bookingRepositoryProvider)
          .streamByRole(userId: params.userId, role: params.role);
    });

final clientBookingsProvider =
    StreamProvider.family<List<BookingModel>, String>((ref, clientId) {
      return ref
          .watch(bookingRepositoryProvider)
          .streamByRole(userId: clientId, role: AppConstants.roleClient);
    });

final artisanBookingsProvider =
    StreamProvider.family<List<BookingModel>, String>((ref, artisanUserId) {
      return ref
          .watch(bookingRepositoryProvider)
          .streamByRole(userId: artisanUserId, role: AppConstants.roleArtisan);
    });

/// Bookings for the signed-in user, whichever role they hold.
final myBookingsProvider = Provider<List<BookingModel>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null || user.uid.isEmpty) return const [];
  return ref
          .watch(bookingsForUserProvider((userId: user.uid, role: user.role)))
          .valueOrNull ??
      const [];
});

/// Count of bookings that still need this user to do something — drives the
/// Bookings tab badge.
final actionableBookingCountProvider = Provider<int>((ref) {
  return ref
      .watch(myBookingsProvider)
      .where((b) => b.status == AppConstants.bookingStatusPending)
      .length;
});
