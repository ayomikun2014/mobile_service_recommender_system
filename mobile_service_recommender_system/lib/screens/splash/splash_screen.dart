import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/constants/app_constants.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/services/supabase_service.dart';
import 'package:mobile_service_recommender_system/theme/app_colors.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile_service_recommender_system/routes/auth_session.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _opacity = 0;
  double _scale = 0.85;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _opacity = 1;
        _scale = 1;
      });
    });
    unawaited(_navigateAfterDelay());
  }

  Future<void> _navigateAfterDelay() async {
    await Future<void>.delayed(AppConstants.splashDuration);
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final onboardingDone =
        prefs.getBool(AppConstants.prefsOnboardingDone) ?? false;

    bool isLoggedIn = false;
    String? role;
    try {
      if (!SupabaseService.isDemoMode) {
        final current = SupabaseService.client.auth.currentUser;
        isLoggedIn = current != null;
        if (current != null) {
          // Resuming a session used to always land on the client dashboard,
          // so an artisan or admin reopening the app got the wrong home.
          final row = await SupabaseService.client
              .from('users')
              .select('role')
              .eq('id', current.id)
              .maybeSingle();
          role = row?['role'] as String?;
        }
      }
    } catch (_) {
      // Demo mode, or the profile row could not be read.
    }

    if (!mounted) return;
    if (!onboardingDone) {
      context.go(AppRoutes.onboarding);
      return;
    }
    if (isLoggedIn) {
      authSession.update(isAuthenticated: true, userRole: role);
      switch (role) {
        case AppConstants.roleAdmin:
          context.go(AppRoutes.adminHome);
          return;
        case AppConstants.roleArtisan:
          context.go(AppRoutes.artisanHome);
          return;
        default:
          context.go(AppRoutes.clientHome);
          return;
      }
    }
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepTeal,
      body: Center(
        child: AnimatedOpacity(
          opacity: _opacity,
          duration: AppConstants.mediumAnimation,
          child: AnimatedScale(
            scale: _scale,
            duration: AppConstants.mediumAnimation,
            curve: Curves.easeOutBack,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.handyman_rounded,
                    size: 64,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  AppConstants.appName,
                  style: AppTextStyles.displaySmall(color: AppColors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  AppConstants.appTagline,
                  style: AppTextStyles.bodyMedium(
                    color: AppColors.white.withValues(alpha: 0.85),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
