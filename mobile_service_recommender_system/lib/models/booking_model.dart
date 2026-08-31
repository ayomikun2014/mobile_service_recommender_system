/// Booking record on the shared `bookings` table.
///
/// The Dart field names below are this app's own; only the column names in
/// [fromMap]/[toMap] are shared with the companion ArtisanHub app, so both
/// apps read and write the exact same rows:
///   scheduledDate -> date_time        scheduledTime -> preferred_time
///   serviceName   -> trade            serviceId     -> category_id
class BookingModel {
  const BookingModel({
    required this.id,
    required this.clientId,
    required this.artisanId,
    this.serviceId = '',
    this.serviceName = '',
    this.categoryId = '',
    this.description = '',
    this.images = const [],
    required this.scheduledDate,
    this.scheduledTime = '',
    this.status = 'pending',
    this.price = 0,
    this.address = '',
    this.latitude = 0,
    this.longitude = 0,
    this.clientName = '',
    this.artisanName = '',
    required this.createdAt,
    required this.updatedAt,
    this.cancellationReason,
    this.rejectionReason,
    this.proposedPrice,
    this.proposedPriceBy,
    this.paymentStatus = 'unpaid',
    this.paymentMethod,
    this.paidAt,
    this.finalCost,
  });

  final String id;
  final String clientId;
  final String artisanId;
  final String serviceId;
  final String serviceName;
  final String categoryId;
  final String description;
  final List<String> images;
  final DateTime scheduledDate;
  final String scheduledTime;
  final String status;
  final double price;
  final String address;
  final double latitude;
  final double longitude;
  final String clientName;
  final String artisanName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? cancellationReason;
  final String? rejectionReason;

  /// Price the client has countered with, awaiting the artisan's approval.
  /// Payment is blocked while this is set.
  final double? proposedPrice;
  final String? proposedPriceBy;

  /// 'unpaid' | 'awaiting_confirmation' | 'paid'
  final String paymentStatus;

  /// 'online' | 'cash'
  final String? paymentMethod;
  final DateTime? paidAt;

  /// Amount actually charged once settled.
  final double? finalCost;

  bool get isPaid => paymentStatus == 'paid';
  bool get isAwaitingPaymentConfirmation =>
      paymentStatus == 'awaiting_confirmation';
  bool get isUnpaid => paymentStatus == 'unpaid';
  bool get paidWithCash => paymentMethod == 'cash';
  bool get hasPendingPriceProposal => proposedPrice != null;

  /// The amount the client should be charged.
  double get amountDue => finalCost ?? price;

  /// Payment opens once a price is agreed and nothing is under negotiation.
  /// `completed` matters: the artisan marking the job done used to close
  /// payment off, so the "Pay now" button vanished while the "Payment due"
  /// banner stayed — leaving the client no way to settle the bill.
  bool get canClientPay =>
      isUnpaid &&
      !hasPendingPriceProposal &&
      price > 0 &&
      (status == 'accepted' ||
          status == 'in_progress' ||
          status == 'completed');

  /// Finished work whose bill is still open.
  ///
  /// Only completed jobs qualify. While the work is still running the booking
  /// belongs in the active list even though nothing has been paid yet — it is
  /// the completion that turns an outstanding balance into something both
  /// sides need chasing.
  bool get awaitsPaymentSettlement => status == 'completed' && !isPaid;

  /// A settled bill closes the booking to cancellation.
  ///
  /// Neither app models a refund, so letting a client cancel after paying
  /// would strand their money against a booking nobody is working on.
  bool get canClientCancel =>
      isUnpaid && (status == 'pending' || status == 'accepted');

  /// Price negotiation closes once money has moved.
  ///
  /// Re-opening it after payment would leave the amount paid and the amount
  /// agreed disagreeing, with nothing in the flow able to settle the gap.
  bool get canRenegotiatePrice =>
      isUnpaid && status != 'cancelled' && status != 'rejected';

  bool get canClientProposePrice =>
      isUnpaid &&
      price > 0 &&
      (status == 'accepted' ||
          status == 'in_progress' ||
          status == 'completed');

  bool get needsArtisanCashConfirmation =>
      isAwaitingPaymentConfirmation && paidWithCash;

  factory BookingModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return BookingModel(
      id: id ?? map['id'] as String? ?? '',
      clientId: (map['clientId'] ?? map['client_id']) as String? ?? '',
      artisanId: (map['artisanId'] ?? map['artisan_id']) as String? ?? '',
      // service_id has no column on the shared table — the category is the
      // service identifier there.
      serviceId: (map['serviceId'] ?? map['service_id'] ?? map['category_id'])
              as String? ??
          '',
      // The companion app stores the trade name in `trade`.
      serviceName:
          (map['serviceName'] ?? map['service_name'] ?? map['trade']) as String? ??
              '',
      categoryId: (map['categoryId'] ?? map['category_id']) as String? ?? '',
      description: map['description'] as String? ?? '',
      images: List<String>.from(map['images'] as List? ?? const []),
      scheduledDate:
          _parseDate(map['date_time'] ?? map['scheduledDate'] ?? map['scheduled_date']),
      scheduledTime: (map['preferred_time'] ??
              map['scheduledTime'] ??
              map['scheduled_time']) as String? ??
          '',
      status: map['status'] as String? ?? 'pending',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      address: map['address'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      clientName: (map['clientName'] ?? map['client_name']) as String? ?? '',
      artisanName: (map['artisanName'] ?? map['artisan_name']) as String? ?? '',
      createdAt: _parseDate(map['createdAt'] ?? map['created_at']),
      updatedAt: _parseDate(map['updatedAt'] ?? map['updated_at']),
      cancellationReason: (map['cancellationReason'] ?? map['cancellation_reason']) as String?,
      rejectionReason: (map['rejectionReason'] ?? map['rejection_reason']) as String?,
      proposedPrice:
          ((map['proposed_price'] ?? map['proposedPrice']) as num?)?.toDouble(),
      proposedPriceBy:
          (map['proposed_price_by'] ?? map['proposedPriceBy']) as String?,
      paymentStatus:
          (map['payment_status'] ?? map['paymentStatus']) as String? ?? 'unpaid',
      paymentMethod: (map['payment_method'] ?? map['paymentMethod']) as String?,
      paidAt: (map['paid_at'] ?? map['paidAt']) != null
          ? _parseDate(map['paid_at'] ?? map['paidAt'])
          : null,
      finalCost: ((map['final_cost'] ?? map['finalCost']) as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'client_id': clientId,
        'artisan_id': artisanId,
        // `service_name` is this app's column; `trade` is the one the
        // companion app renders, so write both to keep the row readable
        // from either side.
        'service_name': serviceName,
        'trade': serviceName,
        'category_id': categoryId.isNotEmpty ? categoryId : serviceId,
        'description': description,
        'images': images,
        'date_time': scheduledDate.toIso8601String(),
        'preferred_time': scheduledTime,
        'status': status,
        'price': price,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'client_name': clientName,
        'artisan_name': artisanName,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'cancellation_reason': cancellationReason,
        'rejection_reason': rejectionReason,
        'proposed_price': proposedPrice,
        'proposed_price_by': proposedPriceBy,
        'payment_status': paymentStatus,
        'payment_method': paymentMethod,
        'paid_at': paidAt?.toIso8601String(),
        'final_cost': finalCost,
      };

  BookingModel copyWith({
    String? id,
    String? clientId,
    String? artisanId,
    String? serviceId,
    String? serviceName,
    String? categoryId,
    String? description,
    List<String>? images,
    DateTime? scheduledDate,
    String? scheduledTime,
    String? status,
    double? price,
    String? address,
    double? latitude,
    double? longitude,
    String? clientName,
    String? artisanName,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? cancellationReason,
    String? rejectionReason,
    double? proposedPrice,
    String? proposedPriceBy,
    String? paymentStatus,
    String? paymentMethod,
    DateTime? paidAt,
    double? finalCost,
  }) {
    return BookingModel(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      artisanId: artisanId ?? this.artisanId,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      categoryId: categoryId ?? this.categoryId,
      description: description ?? this.description,
      images: images ?? this.images,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      status: status ?? this.status,
      price: price ?? this.price,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      clientName: clientName ?? this.clientName,
      artisanName: artisanName ?? this.artisanName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      proposedPrice: proposedPrice ?? this.proposedPrice,
      proposedPriceBy: proposedPriceBy ?? this.proposedPriceBy,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paidAt: paidAt ?? this.paidAt,
      finalCost: finalCost ?? this.finalCost,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  DateTime get scheduledAt => scheduledDate;

  String? get notes => description.isEmpty ? null : description;
}
