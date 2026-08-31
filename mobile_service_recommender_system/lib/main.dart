import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mobile_service_recommender_system/constants/app_constants.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/notification_provider.dart';
import 'package:mobile_service_recommender_system/providers/theme_provider.dart';
import 'package:mobile_service_recommender_system/routes/app_router.dart';
import 'package:mobile_service_recommender_system/services/supabase_service.dart';
import 'package:mobile_service_recommender_system/theme/app_theme.dart';
import 'package:mobile_service_recommender_system/utils/app_error_guard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Installed before anything can fail: replaces Flutter's red error screen
  // and swallows the background Supabase token-refresh errors that fire
  // whenever the device is offline.
  AppErrorGuard.install();

  await SupabaseService.initialize();
  await Hive.initFlutter();
  await Hive.openBox<dynamic>(AppConstants.hiveBoxApp);

  runApp(const ProviderScope(child: ArtisanLinkApp()));
}

class ArtisanLinkApp extends ConsumerWidget {
  const ArtisanLinkApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    // Keeps `users.fcm_token` pointed at the signed-in account for as long as
    // the app is running.
    // Keeps the router's redirect in step with sign-in / sign-out.
    ref.watch(routerSessionProvider);
    ref.watch(pushRegistrationProvider);
    ref.watch(notificationServiceInitProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: appRouter,
    );
  }
}
