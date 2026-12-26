class ClientModel {
  const ClientModel({
    required this.userId,
    this.preferredCategories = const [],
    this.favoriteArtisanIds = const [],
    this.searchHistory = const [],
    this.preferredPriceMin,
    this.preferredPriceMax,
    this.preferredMaxDistanceKm = 50,
    this.latitude,
    this.longitude,
  });

  final String userId;
  final List<String> preferredCategories;
  final List<String> favoriteArtisanIds;
  final List<String> searchHistory;
  final double? preferredPriceMin;
  final double? preferredPriceMax;
  final double preferredMaxDistanceKm;
  final double? latitude;
  final double? longitude;

  factory ClientModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return ClientModel(
      userId: id ?? (map['userId'] ?? map['user_id']) as String? ?? '',
      preferredCategories: List<String>.from(
        (map['preferredCategories'] ?? map['preferred_categories']) as List? ??
            const [],
      ),
      favoriteArtisanIds: List<String>.from(
        (map['favoriteArtisanIds'] ?? map['favorite_artisan_ids']) as List? ??
            const [],
      ),
      searchHistory: List<String>.from(
        (map['searchHistory'] ?? map['search_history']) as List? ?? const [],
      ),
      preferredPriceMin:
          ((map['preferredPriceMin'] ?? map['preferred_price_min']) as num?)
              ?.toDouble(),
      preferredPriceMax:
          ((map['preferredPriceMax'] ?? map['preferred_price_max']) as num?)
              ?.toDouble(),
      preferredMaxDistanceKm:
          ((map['preferredMaxDistanceKm'] ?? map['preferred_max_distance_km'])
                  as num?)
              ?.toDouble() ??
          50,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
    'user_id': userId,
    'preferred_categories': preferredCategories,
    'favorite_artisan_ids': favoriteArtisanIds,
    'search_history': searchHistory,
    'preferred_price_min': preferredPriceMin,
    'preferred_price_max': preferredPriceMax,
    'preferred_max_distance_km': preferredMaxDistanceKm,
    'latitude': latitude,
    'longitude': longitude,
  };

  ClientModel copyWith({
    String? userId,
    List<String>? preferredCategories,
    List<String>? favoriteArtisanIds,
    List<String>? searchHistory,
    double? preferredPriceMin,
    double? preferredPriceMax,
    double? preferredMaxDistanceKm,
    double? latitude,
    double? longitude,
  }) {
    return ClientModel(
      userId: userId ?? this.userId,
      preferredCategories: preferredCategories ?? this.preferredCategories,
      favoriteArtisanIds: favoriteArtisanIds ?? this.favoriteArtisanIds,
      searchHistory: searchHistory ?? this.searchHistory,
      preferredPriceMin: preferredPriceMin ?? this.preferredPriceMin,
      preferredPriceMax: preferredPriceMax ?? this.preferredPriceMax,
      preferredMaxDistanceKm:
          preferredMaxDistanceKm ?? this.preferredMaxDistanceKm,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
