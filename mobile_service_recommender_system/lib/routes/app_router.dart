import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/routes/auth_session.dart';
import 'package:mobile_service_recommender_system/routes/auth_gate.dart';
import 'package:mobile_service_recommender_system/routes/shell_tabs.dart';
import 'package:mobile_service_recommender_system/screens/admin/admin_shell.dart';
import 'package:mobile_service_recommender_system/screens/artisan/artisan_shell.dart';
import 'package:mobile_service_recommender_system/screens/auth/forgot_password_screen.dart';
import 'package:mobile_service_recommender_system/screens/auth/login_screen.dart';
import 'package:mobile_service_recommender_system/screens/auth/register_screen.dart';
import 'package:mobile_service_recommender_system/screens/client/client_shell.dart';
import 'package:mobile_service_recommender_system/screens/client/client_search_screen.dart';
import 'package:mobile_service_recommender_system/screens/client/artisan_detail_screen.dart'
    as client_artisan;
import 'package:mobile_service_recommender_system/screens/client/create_booking_screen.dart';
import 'package:mobile_service_recommender_system/screens/client/favorites_screen.dart'
    as client_favorites;
import 'package:mobile_service_recommender_system/screens/client/notifications_screen.dart'
    as client_notifications;
import 'package:mobile_service_recommender_system/screens/shared/map_screen.dart';
import 'package:mobile_service_recommender_system/screens/shared/review_form_screen.dart';
import 'package:mobile_service_recommender_system/screens/artisan/earnings_screen.dart';
import 'package:mobile_service_recommender_system/screens/artisan/portfolio_screen.dart';
import 'package:mobile_service_recommender_system/screens/admin/admin_announcements_screen.dart';
import 'package:mobile_service_recommender_system/screens/onboarding/onboarding_screen.dart';
import 'package:mobile_service_recommender_system/screens/shared/booking_detail_screen.dart';
import 'package:mobile_service_recommender_system/screens/shared/chat_list_screen.dart';
import 'package:mobile_service_recommender_system/screens/shared/chat_thread_screen.dart';
import 'package:mobile_service_recommender_system/screens/shared/profile_edit_screen.dart';
import 'package:mobile_service_recommender_system/screens/shared/search_screen.dart';
import 'package:mobile_service_recommender_system/screens/shared/settings_screen.dart';
import 'package:mobile_service_recommender_system/screens/splash/splash_screen.dart';
import 'package:mobile_service_recommender_system/screens/artisan/bank_details_screen.dart';

/// Creates the application [GoRouter]. Pass an [AuthGate] from your auth layer
/// (or replace [authGate] when wiring Riverpod/Firebase).
GoRouter createAppRouter({AuthGate? authGate}) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    // Rebuilds the redirect whenever the signed-in state changes. Without it
    // the gate below is evaluated once against a guest session and never again.
    refreshListenable: authSession,
    redirect: (context, state) {
      // A fixed gate can still be injected by tests; otherwise follow the live
      // session.
      final gate =
          authGate ??
          AuthGate(
            isAuthenticated: authSession.isAuthenticated,
            userRole: authSession.userRole,
          );
      return gate.redirectForLocation(state.uri.path);
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // Client tab shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ClientShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.clientHome,
                name: 'clientHome',
                builder: (context, state) => const ClientHomeTab(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/client/search',
                name: 'clientSearchTab',
                builder: (context, state) => const ClientSearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/client/bookings',
                name: 'clientBookingsTab',
                builder: (context, state) => const ClientBookingsTab(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/client/chat',
                name: 'clientChatTab',
                builder: (context, state) => const ChatTab(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/client/profile',
                name: 'clientProfileTab',
                builder: (context, state) => const ClientProfileTab(),
              ),
            ],
          ),
        ],
      ),

      // Artisan tab shell (exact /artisan — detail uses /artisan/:id below)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ArtisanShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.artisanHome,
                name: 'artisanHome',
                builder: (context, state) => const ArtisanDashboardTab(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/artisan/requests',
                name: 'artisanRequestsTab',
                builder: (context, state) => const ArtisanRequestsTab(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/artisan/jobs',
                name: 'artisanJobsTab',
                builder: (context, state) => const ArtisanJobsTab(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/artisan/messages',
                name: 'artisanMessagesTab',
                builder: (context, state) => const ChatTab(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/artisan/profile',
                name: 'artisanProfileTab',
                builder: (context, state) => const ArtisanProfileTab(),
              ),
            ],
          ),
        ],
      ),

      // Admin tab shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AdminShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.adminHome,
                name: 'adminHome',
                builder: (context, state) => const AdminOverviewTab(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/users',
                name: 'adminUsersTab',
                builder: (context, state) => const AdminUsersTab(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/categories',
                name: 'adminCategoriesTab',
                builder: (context, state) => const AdminCategoriesTab(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/reports',
                name: 'adminReportsTab',
                builder: (context, state) => const AdminReportsTab(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/settings',
                name: 'adminSettingsTab',
                builder: (context, state) => const AdminSettingsTab(),
              ),
            ],
          ),
        ],
      ),

      // These must stay ABOVE /artisan/:artisanId. GoRouter takes the
      // first declared match, so when they sat below it '/artisan/earnings'
      // was read as an artisan whose id is "earnings" and opened a blank
      // profile instead.
      GoRoute(
        path: AppRoutes.earnings,
        name: 'earnings',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const EarningsScreen(),
      ),
      GoRoute(
        path: AppRoutes.artisanPortfolio,
        name: 'artisanPortfolio',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PortfolioScreen(),
      ),
      GoRoute(
        path: AppRoutes.artisanBank,
        name: 'artisanBank',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const BankDetailsScreen(),
      ),
      GoRoute(
        path: AppRoutes.artisanDetail,
        name: 'artisanDetail',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final artisanId = state.pathParameters['artisanId'] ?? '';
          return client_artisan.ArtisanDetailScreen(artisanId: artisanId);
        },
      ),
      GoRoute(
        path: AppRoutes.bookingCreate,
        name: 'bookingCreate',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => CreateBookingScreen(
          artisanId: state.uri.queryParameters['artisanId'],
        ),
      ),
      GoRoute(
        path: AppRoutes.bookingDetail,
        name: 'bookingDetail',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId'] ?? '';
          return BookingDetailScreen(bookingId: bookingId);
        },
      ),
      GoRoute(
        path: AppRoutes.chat,
        name: 'chat',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ChatListScreen(),
      ),
      GoRoute(
        path: AppRoutes.chatThread,
        name: 'chatThread',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final chatId = state.pathParameters['chatId'] ?? '';
          // Callers pass the other participant's name so the app bar can show
          // it without a second lookup.
          return ChatThreadScreen(
            chatId: chatId,
            title: state.extra as String?,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.favorites,
        name: 'favorites',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const client_favorites.FavoritesScreen(),
      ),
      GoRoute(
        path: AppRoutes.search,
        name: 'search',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: AppRoutes.profileEdit,
        name: 'profileEdit',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ProfileEditScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        name: 'notifications',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            const client_notifications.NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.map,
        name: 'map',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => MapScreen(
          artisanLat: double.tryParse(state.uri.queryParameters['lat'] ?? ''),
          artisanLng: double.tryParse(state.uri.queryParameters['lng'] ?? ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.adminAnnouncements,
        name: 'adminAnnouncements',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AdminAnnouncementsScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.reviewForm}/:artisanId',
        name: 'reviewForm',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => ReviewFormScreen(
          artisanId: state.pathParameters['artisanId'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.adminComplaints,
        name: 'adminComplaints',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AdminComplaintsTab(),
      ),
    ],
  );
}

/// Default router instance (guest / unauthenticated stub).
final GoRouter appRouter = createAppRouter();
