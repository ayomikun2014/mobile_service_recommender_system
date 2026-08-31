import 'package:mobile_service_recommender_system/constants/app_constants.dart';

class UserModel {
  const UserModel({
    required this.uid,
    required this.email,
    required this.fullName,
    this.phone = '',
    this.photoUrl,
    this.role = AppConstants.roleClient,
    this.address = '',
    this.latitude = 0,
    this.longitude = 0,
    this.isActive = true,
    this.isEmailVerified = false,
    required this.createdAt,
    required this.updatedAt,
    this.fcmToken,
  });

  final String uid;
  final String email;
  final String fullName;
  final String phone;
  final String? photoUrl;
  final String role;
  final String address;
  final double latitude;
  final double longitude;
  final bool isActive;
  final bool isEmailVerified;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? fcmToken;

  bool get isClient => role == AppConstants.roleClient;
  bool get isArtisan => role == AppConstants.roleArtisan;
  bool get isAdmin => role == AppConstants.roleAdmin;

  factory UserModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return UserModel(
      uid: id ?? (map['uid'] ?? map['id']) as String? ?? '',
      email: map['email'] as String? ?? '',
      fullName: (map['fullName'] ?? map['full_name']) as String? ?? '',
      phone: map['phone'] as String? ?? '',
      photoUrl: (map['photoUrl'] ?? map['photo_url']) as String?,
      role: map['role'] as String? ?? AppConstants.roleClient,
      address: map['address'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      isActive: (map['isActive'] ?? map['is_active']) as bool? ?? true,
      isEmailVerified: (map['isEmailVerified'] ?? map['is_email_verified']) as bool? ?? false,
      createdAt: _parseDate(map['createdAt'] ?? map['created_at']),
      updatedAt: _parseDate(map['updatedAt'] ?? map['updated_at']),
      fcmToken: (map['fcmToken'] ?? map['fcm_token']) as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': uid,
        'email': email,
        'full_name': fullName,
        'phone': phone,
        'photo_url': photoUrl,
        'role': role,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'is_active': isActive,
        'is_email_verified': isEmailVerified,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'fcm_token': fcmToken,
      };

  UserModel copyWith({
    String? uid,
    String? email,
    String? fullName,
    String? phone,
    String? photoUrl,
    String? role,
    String? address,
    double? latitude,
    double? longitude,
    bool? isActive,
    bool? isEmailVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? fcmToken,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isActive: isActive ?? this.isActive,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
