class PaymentModel {
  const PaymentModel({
    required this.id,
    required this.bookingId,
    required this.userId,
    required this.amount,
    this.currency = 'NGN',
    required this.reference,
    this.status = 'pending',
    required this.createdAt,
  });

  final String id;
  final String bookingId;
  final String userId;
  final double amount;
  final String currency;
  final String reference;
  final String status;
  final DateTime createdAt;

  factory PaymentModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return PaymentModel(
      id: id ?? map['id'] as String? ?? '',
      bookingId: (map['bookingId'] ?? map['booking_id']) as String? ?? '',
      userId: (map['userId'] ?? map['user_id']) as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      currency: map['currency'] as String? ?? 'NGN',
      reference: map['reference'] as String? ?? '',
      status: map['status'] as String? ?? 'pending',
      createdAt: _parseDate(map['createdAt'] ?? map['created_at']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'booking_id': bookingId,
        'user_id': userId,
        'amount': amount,
        'currency': currency,
        'reference': reference,
        'status': status,
        'created_at': createdAt.toIso8601String(),
      };

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
