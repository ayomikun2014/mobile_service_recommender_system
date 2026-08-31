/// A portfolio item on the shared `portfolio` table.
///
/// One item can carry several photos: `image_url` holds the first (the column
/// is NOT NULL and is what older rows use) and `image_urls` holds them all.
class PortfolioModel {
  const PortfolioModel({
    required this.id,
    required this.artisanId,
    required this.title,
    this.description = '',
    required this.imageUrl,
    this.imageUrls = const [],
    this.categoryId,
    required this.createdAt,
  });

  final String id;
  final String artisanId;
  final String title;
  final String description;
  final String imageUrl;
  final List<String> imageUrls;
  final String? categoryId;
  final DateTime createdAt;

  /// All images, falling back to the single [imageUrl] for rows saved before
  /// multi-image support existed.
  List<String> get allImages => imageUrls.isNotEmpty
      ? imageUrls
      : (imageUrl.isEmpty ? const [] : [imageUrl]);

  bool get hasMultipleImages => allImages.length > 1;

  factory PortfolioModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final single = (map['image_url'] ?? map['imageUrl']) as String? ?? '';
    final many = List<String>.from(map['image_urls'] ?? map['imageUrls'] ?? const [])
        .where((u) => u.isNotEmpty)
        .toList();

    return PortfolioModel(
      id: id ?? map['id'] as String? ?? '',
      artisanId: (map['artisan_id'] ?? map['artisanId']) as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      imageUrl: single,
      imageUrls: many.isNotEmpty ? many : (single.isEmpty ? const [] : [single]),
      categoryId: (map['category_id'] ?? map['categoryId']) as String?,
      createdAt: _parseDate(map['created_at'] ?? map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'artisan_id': artisanId,
        'title': title,
        'description': description,
        'image_url': imageUrl,
        'image_urls': imageUrls.isNotEmpty ? imageUrls : [imageUrl],
        'category_id': categoryId,
        'created_at': createdAt.toIso8601String(),
      };

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
