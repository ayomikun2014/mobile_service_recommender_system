import '../models/booking_model.dart';
import '../models/notification_model.dart';
import '../services/booking_service.dart';
import 'notification_repository.dart';

class BookingRepository {
  BookingRepository(
    this._bookingService, {
    NotificationRepository? notifications,
  }) : _notifications = notifications ?? NotificationRepository();

  final BookingService _bookingService;
  final NotificationRepository _notifications;

  /// Notifications are a side effect: a failure here must never lose the
  /// booking change that just succeeded.
  Future<void> _notify({
    required String userId,
    required String title,
    required String body,
    required String type,
    required String bookingId,
  }) async {
    if (userId.isEmpty) return;
    try {
      await _notifications.create(
        NotificationModel(
          id: '',
          userId: userId,
          title: title,
          body: body,
          type: type,
          data: {'bookingId': bookingId, 'referenceId': bookingId},
          createdAt: DateTime.now(),
        ),
      );
    } catch (_) {
      // Ignored on purpose.
    }
  }

  Future<BookingModel> create(BookingModel booking) async {
    final created = await _bookingService.create(booking);
    await _notify(
      userId: created.artisanId,
      title: 'New booking request',
      body: '${created.clientName} requested ${created.serviceName}.',
      type: 'booking_requested',
      bookingId: created.id,
    );
    return created;
  }

  /// Attaches uploaded photo urls to a booking.
  Future<BookingModel> attachImages(String id, List<String> urls) =>
      _bookingService.attachImages(id, urls);

  Future<BookingModel> accept(String id) async {
    final booking = await _bookingService.accept(id);
    await _notify(
      userId: booking.clientId,
      title: 'Booking accepted',
      body:
          '${booking.artisanName} accepted your ${booking.serviceName} request.',
      type: 'booking_accepted',
      bookingId: booking.id,
    );
    return booking;
  }

  Future<BookingModel> reject(String id) async {
    final booking = await _bookingService.reject(id);
    await _notify(
      userId: booking.clientId,
      title: 'Booking declined',
      body:
          '${booking.artisanName} could not take your ${booking.serviceName} request.',
      type: 'booking_rejected',
      bookingId: booking.id,
    );
    return booking;
  }

  Future<BookingModel> cancel(String id) async {
    final booking = await _bookingService.cancel(id);
    // Whoever did not cancel needs to hear about it; the client cancels far
    // more often, so tell the artisan.
    await _notify(
      userId: booking.artisanId,
      title: 'Booking cancelled',
      body:
          '${booking.clientName} cancelled the ${booking.serviceName} booking.',
      type: 'booking_cancelled',
      bookingId: booking.id,
    );
    return booking;
  }

  Future<BookingModel> reschedule(String id, DateTime newTime) async {
    final booking = await _bookingService.reschedule(id, newTime);
    await _notify(
      userId: booking.clientId,
      title: 'New time proposed',
      body:
          '${booking.artisanName} proposed a new time for ${booking.serviceName}.',
      type: 'booking_rescheduled',
      bookingId: booking.id,
    );
    return booking;
  }

  Future<BookingModel> complete(String id) async {
    final booking = await _bookingService.complete(id);
    await _notify(
      userId: booking.clientId,
      title: 'Job completed',
      body: '${booking.artisanName} marked ${booking.serviceName} as complete.',
      type: 'booking_completed',
      bookingId: booking.id,
    );
    return booking;
  }

  Future<BookingModel> startProgress(String id) async {
    final booking = await _bookingService.startProgress(id);
    await _notify(
      userId: booking.clientId,
      title: 'Work started',
      body: '${booking.artisanName} has started ${booking.serviceName}.',
      type: 'booking_in_progress',
      bookingId: booking.id,
    );
    return booking;
  }

  Future<BookingModel?> getById(String id) => _bookingService.getById(id);

  // ── Price negotiation & payment ────────────────────────────────────────

  Future<BookingModel> setPrice(String id, double amount) =>
      _bookingService.setPrice(id, amount);

  Future<BookingModel> proposePrice(
    String id, {
    required double amount,
    required String proposedBy,
  }) async {
    final booking = await _bookingService.proposePrice(
      id,
      amount: amount,
      proposedBy: proposedBy,
    );
    // Whoever did not propose needs to respond to it.
    final target = proposedBy == booking.clientId
        ? booking.artisanId
        : booking.clientId;
    await _notify(
      userId: target,
      title: 'Price change requested',
      body:
          'A new price of ${amount.toStringAsFixed(0)} was proposed for '
          '${booking.serviceName}.',
      type: 'booking_price_proposed',
      bookingId: booking.id,
    );
    return booking;
  }

  Future<BookingModel> acceptProposedPrice(String id) async {
    // Read who proposed before accepting — accepting clears the field.
    final before = await _bookingService.getById(id);
    final proposer = before?.proposedPriceBy;
    final booking = await _bookingService.acceptProposedPrice(id);
    await _notify(
      userId: proposer ?? booking.clientId,
      title: 'New price accepted',
      body:
          '${booking.artisanName} accepted the new price for '
          '${booking.serviceName}.',
      type: 'booking_price_accepted',
      bookingId: booking.id,
    );
    return booking;
  }

  Future<BookingModel> declineProposedPrice(String id) async {
    final before = await _bookingService.getById(id);
    final proposer = before?.proposedPriceBy;
    final booking = await _bookingService.declineProposedPrice(id);
    await _notify(
      userId: proposer ?? booking.clientId,
      title: 'New price declined',
      body:
          '${booking.artisanName} declined the new price for '
          '${booking.serviceName}.',
      type: 'booking_price_declined',
      bookingId: booking.id,
    );
    return booking;
  }

  Future<BookingModel> recordPayment(
    String id, {
    required String method,
    String? channel,
    required double amount,
  }) async {
    final booking = await _bookingService.recordPayment(
      id,
      method: method,
      channel: channel,
      amount: amount,
    );
    final isCash = method == 'cash';
    await _notify(
      userId: booking.artisanId,
      title: isCash ? 'Cash payment to confirm' : 'Payment received',
      body: isCash
          ? '${booking.clientName} marked this paid by cash — confirm the '
                'amount.'
          : '${booking.clientName} paid ${amount.toStringAsFixed(0)}.',
      type: 'booking_payment',
      bookingId: booking.id,
    );
    return booking;
  }

  Future<BookingModel> confirmCashPayment(
    String id, {
    required double amount,
    required String confirmedBy,
  }) async {
    final booking = await _bookingService.confirmCashPayment(
      id,
      amount: amount,
      confirmedBy: confirmedBy,
    );
    await _notify(
      userId: booking.clientId,
      title: 'Payment confirmed',
      body:
          '${booking.artisanName} confirmed your payment for '
          '${booking.serviceName}.',
      type: 'booking_payment_confirmed',
      bookingId: booking.id,
    );
    return booking;
  }

  Stream<List<BookingModel>> streamByRole({
    required String userId,

    required String role,
  }) => _bookingService.streamByRole(userId: userId, role: role);
}
