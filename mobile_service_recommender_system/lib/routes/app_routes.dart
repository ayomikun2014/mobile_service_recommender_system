/// Named route paths for GoRouter.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  static const String clientHome = '/client';
  static const String artisanHome = '/artisan';
  static const String adminHome = '/admin';

  static const String artisanDetail = '/artisan/:artisanId';
  static const String bookingCreate = '/booking/create';
  static const String bookingDetail = '/booking/:bookingId';
  static const String chat = '/chat';
  static const String chatThread = '/chat/:chatId';
  static const String favorites = '/favorites';
  static const String search = '/search';
  static const String profileEdit = '/profile/edit';
  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String adminAnnouncements = '/admin/announcements';
  static const String adminCategories = '/admin/categories';
  static const String adminReports = '/admin/reports';
  static const String adminComplaints = '/admin/complaints';
  static const String map = '/map';
  static const String reviewForm = '/review';
  static String reviewFormPath(String artisanId) => '/review/$artisanId';

  /// Aliases used by UI screens
  static const String createBooking = bookingCreate;
  static const String editProfile = profileEdit;
  static const String artisanBank = '/artisan/bank';
  static const String artisanJobs = '/artisan/jobs';
  static const String earnings = '/artisan/earnings';
  static const String artisanPortfolio = '/artisan/portfolio';

  static String artisanDetailPath(String artisanId) => '/artisan/$artisanId';
  static String bookingDetailPath(String bookingId) => '/booking/$bookingId';
  static String chatThreadPath(String chatId) => '/chat/$chatId';
}
