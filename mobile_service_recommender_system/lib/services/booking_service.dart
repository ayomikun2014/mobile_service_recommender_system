import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../constants/app_constants.dart';
import '../models/booking_model.dart';
import '../services/demo_data.dart';
import 'supabase_service.dart';

class BookingService {
  BookingService({SupabaseClient? client})
    : _client =
          client ??
          (SupabaseService.isDemoMode ? null : Supabase.instance.client);

  final SupabaseClient? _client;
  final Uuid _uuid = const Uuid();
  final List<BookingModel> _demoBookings = List.from(DemoData.bookings);

  Future<BookingModel> create(BookingModel booking) async {
    final id = booking.id.isEmpty ? _uuid.v4() : booking.id;
    final now = DateTime.now();
    final model = booking.copyWith(
      id: id,
      status: AppConstants.bookingStatusPending,
      createdAt: booking.createdAt,
      updatedAt: now,
    );

    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      _demoBookings.add(model);
      return model;
    }

    await client.from('bookings').upsert(model.toMap());
    return model;
  }

  /// Adds photos to a booking, keeping any already attached. A client can
  /// attach as many as they like.
  Future<BookingModel> attachImages(String bookingId, List<String> urls) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final idx = _demoBookings.indexWhere((b) => b.id == bookingId);
      if (idx < 0) throw StateError('Booking not found');
      _demoBookings[idx] = _demoBookings[idx].copyWith(
        images: [..._demoBookings[idx].images, ...urls],
        updatedAt: DateTime.now(),
      );
      return _demoBookings[idx];
    }

    final existing = await client
        .from('bookings')
        .select('images')
        .eq('id', bookingId)
        .maybeSingle();
    final current = List<String>.from(
      (existing?['images'] as List?) ?? const [],
    );

    final res = await client
        .from('bookings')
        .update({
          'images': [...current, ...urls],
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', bookingId)
        .select()
        .single();

    return BookingModel.fromMap(res, id: res['id'] as String? ?? bookingId);
  }

  Future<BookingModel> accept(String bookingId) =>
      _updateStatus(bookingId, AppConstants.bookingStatusAccepted);

  Future<BookingModel> reject(String bookingId) =>
      _updateStatus(bookingId, AppConstants.bookingStatusRejected);

  Future<BookingModel> cancel(String bookingId) =>
      _updateStatus(bookingId, AppConstants.bookingStatusCancelled);

  Future<BookingModel> startProgress(String bookingId) =>
      _updateStatus(bookingId, AppConstants.bookingStatusInProgress);

  Future<BookingModel> complete(String bookingId) =>
      _updateStatus(bookingId, AppConstants.bookingStatusCompleted);

  Future<BookingModel> reschedule(String bookingId, DateTime newTime) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final idx = _demoBookings.indexWhere((b) => b.id == bookingId);
      if (idx < 0) throw StateError('Booking not found');
      _demoBookings[idx] = _demoBookings[idx].copyWith(
        scheduledDate: newTime,
        updatedAt: DateTime.now(),
      );
      return _demoBookings[idx];
    }

    await client
        .from('bookings')
        .update({
          // Shared column is `date_time`.
          'date_time': newTime.toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', bookingId);

    final res = await client
        .from('bookings')
        .select()
        .eq('id', bookingId)
        .single();
    return BookingModel.fromMap(res, id: res['id']);
  }

  Future<BookingModel> _updateStatus(String bookingId, String status) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final idx = _demoBookings.indexWhere((b) => b.id == bookingId);
      if (idx < 0) throw StateError('Booking not found');
      _demoBookings[idx] = _demoBookings[idx].copyWith(
        status: status,
        updatedAt: DateTime.now(),
      );
      return _demoBookings[idx];
    }

    await client
        .from('bookings')
        .update({
          'status': status,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', bookingId);

    final res = await client
        .from('bookings')
        .select()
        .eq('id', bookingId)
        .single();
    return BookingModel.fromMap(res, id: res['id']);
  }

  Stream<List<BookingModel>> streamByRole({
    required String userId,
    required String role,
  }) {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final filtered = _demoBookings.where((b) {
        if (role == AppConstants.roleArtisan) {
          return b.artisanId == userId;
        }
        return b.clientId == userId;
      }).toList();
      return Stream.value(filtered);
    }

    final column = role == AppConstants.roleArtisan
        ? 'artisan_id'
        : 'client_id';

    return client
        .from('bookings')
        .stream(primaryKey: ['id'])
        .eq(column, userId)
        .map(
          (list) =>
              list.map((d) => BookingModel.fromMap(d, id: d['id'])).toList(),
        );
  }

  // ── Price negotiation ──────────────────────────────────────────────────
  // Column names below are shared with the companion ArtisanHub app, so a
  // negotiation started in one app can be answered in the other.

  /// Client counters the artisan's quote; payment stays blocked until answered.
  Future<BookingModel> proposePrice(
    String bookingId, {
    required double amount,
    required String proposedBy,
  }) => _patch(bookingId, {
    'proposed_price': amount,
    'proposed_price_by': proposedBy,
  });

  /// Artisan accepts the counter-offer — it becomes the agreed price.
  Future<BookingModel> acceptProposedPrice(String bookingId) async {
    final booking = await getById(bookingId);
    final proposed = booking?.proposedPrice;
    if (proposed == null) throw StateError('No price change to approve');
    return _patch(bookingId, {
      'price': proposed,
      'proposed_price': null,
      'proposed_price_by': null,
    });
  }

  /// Artisan rejects the counter-offer — the original quote stands.
  Future<BookingModel> declineProposedPrice(String bookingId) =>
      _patch(bookingId, {'proposed_price': null, 'proposed_price_by': null});

  /// Artisan sets or updates the agreed price.
  Future<BookingModel> setPrice(String bookingId, double amount) =>
      _patch(bookingId, {'price': amount});

  // ── Payment ────────────────────────────────────────────────────────────

  /// Records a payment. Online settles immediately; cash waits on the artisan
  /// to confirm they received it.
  Future<BookingModel> recordPayment(
    String bookingId, {
    required String method,
    String? channel,
    required double amount,
  }) async {
    final booking = await getById(bookingId);
    if (booking == null) throw StateError('Booking not found');

    final now = DateTime.now();
    final isOnline = method == 'online';
    final client = _client;

    if (!(SupabaseService.isDemoMode || client == null)) {
      await client.from('payments').upsert({
        'id': _uuid.v4(),
        'booking_id': bookingId,
        'client_id': booking.clientId,
        'artisan_id': booking.artisanId,
        'amount': amount,
        'method': method,
        'channel': channel,
        'status': isOnline ? 'success' : 'pending',
        'reference': generateReference(),
        'created_at': now.toIso8601String(),
        'confirmed_at': isOnline ? now.toIso8601String() : null,
      });
      if (isOnline) await _creditArtisan(client, booking.artisanId, amount);
    }

    return _patch(bookingId, {
      'payment_status': isOnline ? 'paid' : 'awaiting_confirmation',
      'payment_method': method,
      if (isOnline) 'paid_at': now.toIso8601String(),
      if (isOnline) 'final_cost': amount,
    });
  }

  /// Artisan confirms a cash payment and states what they received.
  Future<BookingModel> confirmCashPayment(
    String bookingId, {
    required double amount,
    required String confirmedBy,
  }) async {
    final booking = await getById(bookingId);
    if (booking == null) throw StateError('Booking not found');

    final now = DateTime.now();
    final client = _client;

    if (!(SupabaseService.isDemoMode || client == null)) {
      await client
          .from('payments')
          .update({
            'status': 'success',
            'amount': amount,
            'confirmed_at': now.toIso8601String(),
            'confirmed_by': confirmedBy,
          })
          .eq('booking_id', bookingId)
          .eq('status', 'pending');
      await _creditArtisan(client, booking.artisanId, amount);
    }

    return _patch(bookingId, {
      'payment_status': 'paid',
      'paid_at': now.toIso8601String(),
      'final_cost': amount,
    });
  }

  /// Adds a settled payment to the artisan's running earnings total.
  Future<void> _creditArtisan(
    SupabaseClient client,
    String artisanId,
    double amount,
  ) async {
    try {
      final row = await client
          .from('artisans')
          .select('total_earnings')
          .eq('id', artisanId)
          .maybeSingle();
      final earnings = ((row?['total_earnings'] as num?) ?? 0).toDouble();
      await client
          .from('artisans')
          .update({
            'total_earnings': earnings + amount,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', artisanId);
    } catch (_) {
      // Earnings are a running tally — never fail the payment over them.
    }
  }

  /// Gateway-style reference, e.g. `AL-9F2C4A81B3D0`.
  String generateReference({String prefix = 'AL'}) =>
      '$prefix-${_uuid.v4().replaceAll('-', '').substring(0, 12).toUpperCase()}';

  /// Applies [data] to a booking and returns the refreshed row.
  Future<BookingModel> _patch(
    String bookingId,
    Map<String, dynamic> data,
  ) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      final idx = _demoBookings.indexWhere((b) => b.id == bookingId);
      if (idx < 0) throw StateError('Booking not found');
      _demoBookings[idx] = _demoBookings[idx].copyWith(
        proposedPrice: data['proposed_price'] as double?,
        paymentStatus: data['payment_status'] as String?,
        paymentMethod: data['payment_method'] as String?,
        finalCost: data['final_cost'] as double?,
        price: data['price'] as double?,
        updatedAt: DateTime.now(),
      );
      return _demoBookings[idx];
    }

    await client
        .from('bookings')
        .update({...data, 'updated_at': DateTime.now().toIso8601String()})
        .eq('id', bookingId);

    final res = await client
        .from('bookings')
        .select()
        .eq('id', bookingId)
        .single();
    return BookingModel.fromMap(res, id: res['id']);
  }

  Future<BookingModel?> getById(String id) async {
    final client = _client;
    if (SupabaseService.isDemoMode || client == null) {
      try {
        return _demoBookings.firstWhere((b) => b.id == id);
      } catch (_) {
        return null;
      }
    }
    final res = await client
        .from('bookings')
        .select()
        .eq('id', id)
        .maybeSingle();
    if (res == null) return null;
    return BookingModel.fromMap(res, id: res['id']);
  }
}
