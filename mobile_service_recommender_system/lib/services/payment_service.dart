import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../models/payment_model.dart';
import 'firebase_service.dart';

/// Paystack integration stub — optional payment module.
/// Set [paystackSecretKey] and enable [useLivePaystack] for production.
class PaymentService {
  PaymentService({http.Client? client, this.paystackSecretKey = ''})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String paystackSecretKey;

  /// When false, verify always succeeds in demo/offline mode.
  static const bool useLivePaystack = false;

  final Uuid _uuid = const Uuid();

  String generateReference({String prefix = 'AL'}) {
    return '$prefix-${_uuid.v4().replaceAll('-', '').substring(0, 12).toUpperCase()}';
  }

  Future<PaymentModel> initiatePayment({
    required String bookingId,
    required String userId,
    required double amount,
    required String email,
  }) async {
    final reference = generateReference();
    return PaymentModel(
      id: _uuid.v4(),
      bookingId: bookingId,
      userId: userId,
      amount: amount,
      reference: reference,
      status: 'pending',
      createdAt: DateTime.now(),
    );
  }

  Future<PaymentModel> verifyPayment(String reference) async {
    if (FirebaseService.isDemoMode ||
        !useLivePaystack ||
        paystackSecretKey.isEmpty) {
      return PaymentModel(
        id: _uuid.v4(),
        bookingId: '',
        userId: '',
        amount: 0,
        reference: reference,
        status: 'success',
        createdAt: DateTime.now(),
      );
    }

    final uri = Uri.parse(
      'https://api.paystack.co/transaction/verify/$reference',
    );
    final response = await _client.get(
      uri,
      headers: {
        'Authorization': 'Bearer $paystackSecretKey',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception(
        'We could not confirm that payment. If money left your account, contact support before paying again.',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>? ?? {};
    final status = data['status'] == 'success' ? 'success' : 'failed';
    final amount = ((data['amount'] as num?) ?? 0) / 100;

    return PaymentModel(
      id: _uuid.v4(),
      bookingId: data['metadata']?['bookingId'] as String? ?? '',
      userId: data['metadata']?['userId'] as String? ?? '',
      amount: amount.toDouble(),
      reference: reference,
      status: status,
      createdAt: DateTime.now(),
    );
  }
}
