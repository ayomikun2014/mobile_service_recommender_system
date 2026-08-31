class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.bookingId,
    required this.clientId,
    required this.artisanId,
    required this.rating,
    this.comment = '',
    this.photos = const [],
    this.clientName = '',
    required this.createdAt,
  });

  final String id;
  final String bookingId;
  final String clientId;
  final String artisanId;
  final int rating;
  final String comment;
  final List<String> photos;
  final String clientName;
  final DateTime createdAt;

  factory ReviewModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return ReviewModel(
      id: id ?? map['id'] as String? ?? '',
      bookingId: (map['bookingId'] ?? map['booking_id']) as String? ?? '',
      clientId: (map['clientId'] ?? map['client_id']) as String? ?? '',
      artisanId: (map['artisanId'] ?? map['artisan_id']) as String? ?? '',
      rating: (map['rating'] as num?)?.toInt() ?? 0,
      comment: map['comment'] as String? ?? '',
      // Shared column is `photo_urls`.
      photos: List<String>.from(map['photo_urls'] ?? map['photos'] ?? const []),
      clientName: (map['clientName'] ?? map['client_name']) as String? ?? '',
      createdAt: _parseDate(map['createdAt'] ?? map['created_at']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'booking_id': bookingId,
        'client_id': clientId,
        'artisan_id': artisanId,
        'rating': rating,
        'comment': comment,
        'photo_urls': photos,
        'client_name': clientName,
        'created_at': createdAt.toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  static List<ReviewModel> demoForArtisan(String artisanId) => [
        ReviewModel(
          id: 'r1',
          bookingId: 'b1',
          clientId: 'c1',
          artisanId: artisanId,
          clientName: 'Jane D.',
          rating: 5,
          comment: 'Professional and on time.',
          createdAt: DateTime.now().subtract(const Duration(days: 7)),
        ),
        ReviewModel(
          id: 'r2',
          bookingId: 'b2',
          clientId: 'c2',
          artisanId: artisanId,
          clientName: 'Michael T.',
          rating: 4,
          comment: 'Great work, fair price.',
          createdAt: DateTime.now().subtract(const Duration(days: 14)),
        ),
      ];
}
