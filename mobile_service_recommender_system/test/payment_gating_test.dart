import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_service_recommender_system/models/booking_model.dart';

/// The artisan marking a job complete used to close payment off: the "Pay now"
/// button disappeared while the "Payment due" banner stayed, leaving the client
/// no way to settle the bill.
BookingModel booking({
  required String status,
  String paymentStatus = 'unpaid',
  double price = 15000,
  double? proposedPrice,
}) {
  final now = DateTime.now();
  return BookingModel(
    id: 'b1',
    clientId: 'c1',
    artisanId: 'a1',
    scheduledDate: now,
    createdAt: now,
    updatedAt: now,
    status: status,
    price: price,
    paymentStatus: paymentStatus,
    proposedPrice: proposedPrice,
  );
}

void main() {
  group('client can pay', () {
    test('after the artisan marks the job complete', () {
      expect(booking(status: 'completed').canClientPay, isTrue);
    });

    test('and still while accepted or in progress', () {
      expect(booking(status: 'accepted').canClientPay, isTrue);
      expect(booking(status: 'in_progress').canClientPay, isTrue);
    });
  });

  group('client cannot pay', () {
    test('once already paid', () {
      expect(
        booking(status: 'completed', paymentStatus: 'paid').canClientPay,
        isFalse,
      );
    });

    test('while a price change is on the table', () {
      expect(
        booking(status: 'completed', proposedPrice: 20000).canClientPay,
        isFalse,
      );
    });

    test('before a price has been agreed', () {
      expect(booking(status: 'completed', price: 0).canClientPay, isFalse);
    });

    test('when the booking never got going', () {
      expect(booking(status: 'pending').canClientPay, isFalse);
      expect(booking(status: 'cancelled').canClientPay, isFalse);
      expect(booking(status: 'rejected').canClientPay, isFalse);
    });
  });

  test('the amount due survives completion', () {
    expect(booking(status: 'completed').amountDue, 15000);
  });

  group('paying closes the booking', () {
    test('a paid booking can no longer be cancelled', () {
      expect(booking(status: 'accepted').canClientCancel, isTrue);
      expect(
        booking(status: 'accepted', paymentStatus: 'paid').canClientCancel,
        isFalse,
      );
    });

    test('cash awaiting confirmation also blocks cancelling', () {
      expect(
        booking(
          status: 'accepted',
          paymentStatus: 'awaiting_confirmation',
        ).canClientCancel,
        isFalse,
      );
    });

    test('a paid booking can no longer be re-priced', () {
      expect(booking(status: 'accepted').canRenegotiatePrice, isTrue);
      expect(
        booking(status: 'accepted', paymentStatus: 'paid').canRenegotiatePrice,
        isFalse,
      );
      expect(
        booking(status: 'completed', paymentStatus: 'paid').canRenegotiatePrice,
        isFalse,
      );
    });

    test('cancelling was never available once work is under way', () {
      expect(booking(status: 'in_progress').canClientCancel, isFalse);
      expect(booking(status: 'completed').canClientCancel, isFalse);
    });
  });
}
