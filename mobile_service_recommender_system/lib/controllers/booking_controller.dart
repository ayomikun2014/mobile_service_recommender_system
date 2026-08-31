import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/booking_model.dart';
import '../providers/core_providers.dart';

class BookingController {
  BookingController(this._ref);

  final Ref _ref;

  Future<BookingModel> create(BookingModel booking) =>
      _ref.read(bookingRepositoryProvider).create(booking);

  Future<BookingModel> accept(String id) =>
      _ref.read(bookingRepositoryProvider).accept(id);

  Future<BookingModel> reject(String id) =>
      _ref.read(bookingRepositoryProvider).reject(id);

  Future<BookingModel> cancel(String id) =>
      _ref.read(bookingRepositoryProvider).cancel(id);

  Future<BookingModel> reschedule(String id, DateTime when) =>
      _ref.read(bookingRepositoryProvider).reschedule(id, when);

  Future<BookingModel> complete(String id) =>
      _ref.read(bookingRepositoryProvider).complete(id);

  Future<BookingModel> startProgress(String id) =>
      _ref.read(bookingRepositoryProvider).startProgress(id);
}

final bookingControllerProvider = Provider<BookingController>((ref) {
  return BookingController(ref);
});
