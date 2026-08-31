import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/admin_repository.dart';
import '../repositories/artisan_repository.dart';
import '../repositories/auth_repository.dart';
import '../repositories/booking_repository.dart';
import '../repositories/category_repository.dart';
import '../repositories/chat_repository.dart';
import '../repositories/favorite_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/portfolio_repository.dart';
import '../repositories/review_repository.dart';
import '../repositories/user_repository.dart';
import '../services/auth_service.dart';
import '../services/booking_service.dart';
import '../services/chat_service.dart';
import '../services/local_storage_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/payment_service.dart';
import '../services/recommendation_engine.dart';
import '../services/storage_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final storageServiceProvider =
    Provider<StorageService>((ref) => StorageService());

final locationServiceProvider =
    Provider<LocationService>((ref) => LocationService());

final notificationServiceProvider =
    Provider<NotificationService>((ref) => NotificationService());

final chatServiceProvider = Provider<ChatService>((ref) => ChatService());

final bookingServiceProvider =
    Provider<BookingService>((ref) => BookingService());

final paymentServiceProvider =
    Provider<PaymentService>((ref) => PaymentService());

final recommendationEngineProvider =
    Provider<RecommendationEngine>((ref) => RecommendationEngine());

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

final artisanRepositoryProvider = Provider<ArtisanRepository>((ref) {
  return ArtisanRepository();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(authServiceProvider));
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(ref.watch(bookingServiceProvider));
});

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository(
    artisanRepository: ref.watch(artisanRepositoryProvider),
  );
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository();
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.watch(chatServiceProvider));
});

final notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) => NotificationRepository());

final portfolioRepositoryProvider = Provider<PortfolioRepository>((ref) {
  return PortfolioRepository();
});

final favoriteRepositoryProvider = Provider<FavoriteRepository>((ref) {
  return FavoriteRepository();
});

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(
    userRepository: ref.watch(userRepositoryProvider),
  );
});
