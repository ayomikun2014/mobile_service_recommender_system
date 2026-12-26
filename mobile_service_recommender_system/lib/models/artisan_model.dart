import 'package:mobile_service_recommender_system/utils/formatters.dart';

class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    required this.price,
    this.description = '',
    this.unit = 'job',
  });

  final String id;
  final String name;
  final String categoryId;
  final String categoryName;
  final double price;
  final String description;
  final String unit;

  int get durationMinutes => 60;

  factory ServiceItem.fromMap(Map<String, dynamic> map) {
    return ServiceItem(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      categoryId: (map['categoryId'] ?? map['category_id']) as String? ?? '',
      categoryName:
          (map['categoryName'] ?? map['category_name']) as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      description: map['description'] as String? ?? '',
      unit: map['unit'] as String? ?? 'job',
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'category_id': categoryId,
    'category_name': categoryName,
    'price': price,
    'description': description,
    'unit': unit,
  };

  ServiceItem copyWith({
    String? id,
    String? name,
    String? categoryId,
    String? categoryName,
    double? price,
    String? description,
    String? unit,
  }) {
    return ServiceItem(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      price: price ?? this.price,
      description: description ?? this.description,
      unit: unit ?? this.unit,
    );
  }
}

class ArtisanModel {
  const ArtisanModel({
    required this.userId,
    required this.businessName,
    this.description = '',
    this.logoUrl,
    this.galleryImages = const [],
    this.categories = const [],
    this.services = const [],
    this.yearsOfExperience = 0,
    this.certificates = const [],
    this.isAvailable = true,
    this.isVerified = false,
    this.isApproved = false,
    this.status = 'pending',
    this.averageRating = 0,
    this.totalReviews = 0,
    this.totalBookings = 0,
    this.completedJobs = 0,
    this.totalEarnings = 0,
    this.basePrice = 0,
    this.maxPrice = 0,
    this.latitude = 0,
    this.longitude = 0,
    this.address = '',
    this.city = '',
    this.bankName = '',
    this.bankAccountNumber = '',
    this.bankAccountName = '',
    required this.lastActiveAt,
    required this.createdAt,
  });

  final String userId;
  final String businessName;
  final String description;
  final String? logoUrl;
  final List<String> galleryImages;
  final List<String> categories;
  final List<ServiceItem> services;
  final int yearsOfExperience;
  final List<String> certificates;
  final bool isAvailable;
  final bool isVerified;
  final bool isApproved;
  final String status;
  final double averageRating;
  final int totalReviews;
  final int totalBookings;
  final int completedJobs;

  /// Running total credited each time a payment settles.
  final double totalEarnings;
  final double basePrice;

  /// Upper end of the artisan's price range (`max_price`).
  final double maxPrice;
  final double latitude;
  final double longitude;
  final String address;
  final String city;

  /// Bank details shown to a client paying by transfer.
  final String bankName;
  final String bankAccountNumber;
  final String bankAccountName;

  final DateTime lastActiveAt;
  final DateTime createdAt;

  bool get hasBankDetails =>
      bankName.isNotEmpty && bankAccountNumber.isNotEmpty;

  String get id => userId;
  double get rating => averageRating;
  int get bookingsCount => totalBookings;
  int get bookingCount => totalBookings;
  String get name => businessName;
  String? get photoUrl => logoUrl;
  double get startingPrice => basePrice;

  /// Human label for the range shown on the client home cards.
  String get priceRangeLabel {
    if (basePrice <= 0 && maxPrice <= 0) return 'Price on request';
    if (maxPrice <= 0 || maxPrice == basePrice) {
      return 'From ${Formatters.currency(basePrice)}';
    }
    return '${Formatters.currency(basePrice)} - ${Formatters.currency(maxPrice)}';
  }

  int get reviewCount => totalReviews;
  String? get bio => description.isEmpty ? null : description;
  String get categoryId =>
      categories.isEmpty ? '' : categories.first.toLowerCase();

  /// [categories] holds slugs so they match booking/category ids, so turn the
  /// slug back into something presentable for display.
  String get categoryName =>
      categories.isEmpty ? 'General' : _prettify(categories.first);

  static String _prettify(String value) => value
      .replaceAll('_', ' ')
      .split(' ')
      .where((w) => w.isNotEmpty)
      .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');

  static String _slugify(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  double? get distanceKm => null;

  factory ArtisanModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final status = map['status'] as String? ?? 'pending';
    return ArtisanModel(
      // The shared table keys artisans by their user id, so `id` IS the uid.
      userId:
          id ?? (map['id'] ?? map['userId'] ?? map['user_id']) as String? ?? '',
      businessName:
          (map['businessName'] ?? map['business_name']) as String? ?? '',
      description:
          (map['service_description'] ?? map['description']) as String? ?? '',
      logoUrl:
          (map['photo_url'] ?? map['logoUrl'] ?? map['logo_url']) as String?,
      galleryImages: List<String>.from(
        map['portfolio_urls'] ??
            map['galleryImages'] ??
            map['gallery_images'] ??
            const [],
      ),
      // Fall back to the companion app's single category. Use `category_id`
      // (the slug, e.g. `pop_installer`) rather than `trade` (the display
      // name) — the recommendation engine matches these against booking
      // `category_id`s and the categories table, which are both slugs.
      categories:
          List<String>.from(map['categories'] as List? ?? const []).isNotEmpty
          ? List<String>.from(map['categories'] as List)
          : [
              if ((map['category_id'] as String? ?? '').isNotEmpty)
                map['category_id'] as String
              else if ((map['trade'] as String? ?? '').isNotEmpty)
                _slugify(map['trade'] as String),
            ],
      // `services` is a nested list this app owns; the shared table has no
      // column for it, so it stays empty when the row came from the other app.
      services: (map['services'] as List? ?? const [])
          .map((e) => ServiceItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      yearsOfExperience:
          ((map['years_of_experience'] ??
                      map['yearsOfExperience'] ??
                      map['experience_years'])
                  as num?)
              ?.toInt() ??
          0,
      certificates: List<String>.from(
        map['skills'] ?? map['certificates'] ?? const [],
      ),
      isAvailable: (map['isAvailable'] ?? map['is_available']) as bool? ?? true,
      isVerified: (map['isVerified'] ?? map['is_verified']) as bool? ?? false,
      // No `is_approved` column — approval is expressed by the status.
      isApproved:
          (map['isApproved'] ?? map['is_approved']) as bool? ??
          (status == 'approved'),
      status: status,
      averageRating:
          ((map['rating_avg'] ?? map['averageRating'] ?? map['average_rating'])
                  as num?)
              ?.toDouble() ??
          0,
      totalReviews:
          ((map['rating_count'] ?? map['totalReviews'] ?? map['total_reviews'])
                  as num?)
              ?.toInt() ??
          0,
      totalBookings:
          ((map['totalBookings'] ?? map['total_bookings']) as num?)?.toInt() ??
          0,
      completedJobs:
          ((map['completed_bookings'] ??
                      map['completedJobs'] ??
                      map['completed_jobs'])
                  as num?)
              ?.toInt() ??
          0,
      totalEarnings:
          ((map['total_earnings'] ?? map['totalEarnings']) as num?)
              ?.toDouble() ??
          0,
      maxPrice:
          ((map['max_price'] ?? map['maxPrice']) as num?)?.toDouble() ?? 0,
      basePrice:
          ((map['min_price'] ?? map['basePrice'] ?? map['base_price']) as num?)
              ?.toDouble() ??
          0,
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      address: map['address'] as String? ?? '',
      city: map['city'] as String? ?? '',
      bankName: (map['bank_name'] ?? map['bankName']) as String? ?? '',
      bankAccountNumber:
          (map['bank_account_number'] ?? map['bankAccountNumber']) as String? ??
          '',
      bankAccountName:
          (map['bank_account_name'] ?? map['bankAccountName']) as String? ?? '',
      // No `last_active_at` column on the shared table; updated_at is the
      // closest equivalent both apps maintain.
      lastActiveAt: _parseDate(
        map['lastActiveAt'] ?? map['last_active_at'] ?? map['updated_at'],
      ),
      createdAt: _parseDate(map['createdAt'] ?? map['created_at']),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': userId,
    'business_name': businessName,
    'service_description': description,
    'photo_url': logoUrl,
    'portfolio_urls': galleryImages,
    'categories': categories,
    // Keep the companion app's single-trade fields in step with the first
    // category so its listings/search still render this artisan: `trade`
    // is the display name, `category_id` the slug.
    if (categories.isNotEmpty) 'trade': _prettify(categories.first),
    if (categories.isNotEmpty) 'category_id': categories.first.toLowerCase(),
    'skills': certificates,
    'years_of_experience': yearsOfExperience,
    'is_available': isAvailable,
    'is_verified': isVerified,
    'status': status,
    'rating_avg': averageRating,
    'rating_count': totalReviews,
    'total_bookings': totalBookings,
    'completed_bookings': completedJobs,
    'total_earnings': totalEarnings,
    'min_price': basePrice,
    'max_price': maxPrice,
    'latitude': latitude,
    'longitude': longitude,
    'address': address,
    'city': city,
    'bank_name': bankName,
    'bank_account_number': bankAccountNumber,
    'bank_account_name': bankAccountName,
    'created_at': createdAt.toIso8601String(),
    'updated_at': DateTime.now().toIso8601String(),
  };

  ArtisanModel copyWith({
    String? userId,
    String? businessName,
    String? description,
    String? logoUrl,
    List<String>? galleryImages,
    List<String>? categories,
    List<ServiceItem>? services,
    int? yearsOfExperience,
    List<String>? certificates,
    bool? isAvailable,
    bool? isVerified,
    bool? isApproved,
    String? status,
    double? averageRating,
    int? totalReviews,
    int? totalBookings,
    int? completedJobs,
    double? totalEarnings,
    double? basePrice,
    double? maxPrice,
    double? latitude,
    double? longitude,
    String? address,
    String? city,
    String? bankName,
    String? bankAccountNumber,
    String? bankAccountName,
    DateTime? lastActiveAt,
    DateTime? createdAt,
  }) {
    return ArtisanModel(
      userId: userId ?? this.userId,
      businessName: businessName ?? this.businessName,
      description: description ?? this.description,
      logoUrl: logoUrl ?? this.logoUrl,
      galleryImages: galleryImages ?? this.galleryImages,
      categories: categories ?? this.categories,
      services: services ?? this.services,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      certificates: certificates ?? this.certificates,
      isAvailable: isAvailable ?? this.isAvailable,
      isVerified: isVerified ?? this.isVerified,
      isApproved: isApproved ?? this.isApproved,
      status: status ?? this.status,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      totalBookings: totalBookings ?? this.totalBookings,
      completedJobs: completedJobs ?? this.completedJobs,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      basePrice: basePrice ?? this.basePrice,
      maxPrice: maxPrice ?? this.maxPrice,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      city: city ?? this.city,
      bankName: bankName ?? this.bankName,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      bankAccountName: bankAccountName ?? this.bankAccountName,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
