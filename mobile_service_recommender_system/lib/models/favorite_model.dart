class FavoriteModel {
  const FavoriteModel({
    required this.id,
    required this.clientId,
    required this.artisanId,
    this.artisanName = '',
    this.artisanLogo,
    required this.createdAt,
  });

  final String id;
  final String clientId;
  final String artisanId;
  final String artisanName;
  final String? artisanLogo;
  final DateTime createdAt;

  factory FavoriteModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return FavoriteModel(
      id: id ?? map['id'] as String? ?? '',
      clientId: (map['clientId'] ?? map['client_id']) as String? ?? '',
      artisanId: (map['artisanId'] ?? map['artisan_id']) as String? ?? '',
      artisanName: (map['artisanName'] ?? map['artisan_name']) as String? ?? '',
      artisanLogo: (map['artisanLogo'] ?? map['artisan_logo']) as String?,
      createdAt: _parseDate(map['createdAt'] ?? map['created_at']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'client_id': clientId,
        'artisan_id': artisanId,
        'artisan_name': artisanName,
        'artisan_logo': artisanLogo,
        'created_at': createdAt.toIso8601String(),
      };

  FavoriteModel copyWith({
    String? id,
    String? clientId,
    String? artisanId,
    String? artisanName,
    String? artisanLogo,
    DateTime? createdAt,
  }) {
    return FavoriteModel(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      artisanId: artisanId ?? this.artisanId,
      artisanName: artisanName ?? this.artisanName,
      artisanLogo: artisanLogo ?? this.artisanLogo,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
