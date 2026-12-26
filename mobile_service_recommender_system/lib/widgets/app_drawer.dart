import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/constants/app_constants.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/theme/app_colors.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/profile_avatar.dart';

/// Side drawer shared by the client and artisan shells.
///
/// The app previously had no drawer at all and logout lived only inside
/// Settings, which was easy to miss.
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final router = GoRouter.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref.read(authRepositoryProvider).logout();
    } catch (_) {
      // Still send them to login even if the sign-out call fails.
    }
    router.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final isArtisan = user?.role == AppConstants.roleArtisan;
    final isAdmin = user?.role == AppConstants.roleAdmin;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primaryContainer,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ProfileAvatar(
                  name: user?.fullName ?? 'Guest',
                  imageUrl: user?.photoUrl,
                  size: 52,
                ),
                const SizedBox(height: 10),
                Text(
                  user?.fullName.isNotEmpty == true
                      ? user!.fullName
                      : AppConstants.appName,
                  style: AppTextStyles.titleMedium(color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (user?.email.isNotEmpty == true)
                  Text(
                    user!.email,
                    style: AppTextStyles.caption(color: Colors.white70),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Notifications'),
            onTap: () {
              Navigator.pop(context);
              context.push(AppRoutes.notifications);
            },
          ),
          if (!isArtisan && !isAdmin)
            ListTile(
              leading: const Icon(Icons.favorite_outline),
              title: const Text('Favorites'),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.favorites);
              },
            ),
          if (isArtisan)
            ListTile(
              leading: const Icon(Icons.bar_chart_outlined),
              title: const Text('Earnings'),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.earnings);
              },
            ),
          if (isArtisan)
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Portfolio'),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.artisanPortfolio);
              },
            ),
          if (isAdmin) ...[
            ListTile(
              leading: const Icon(Icons.campaign_outlined),
              title: const Text('Announcements'),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.adminAnnouncements);
              },
            ),
            ListTile(
              leading: const Icon(Icons.report_gmailerrorred_outlined),
              title: const Text('Complaints'),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.adminComplaints);
              },
            ),
          ],
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              context.push(AppRoutes.settings);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: AppColors.error),
            title: Text(
              'Log out',
              style: AppTextStyles.bodyMedium(
                color: AppColors.error,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
            onTap: () {
              Navigator.pop(context);
              _logout(context, ref);
            },
          ),
        ],
      ),
    );
  }
}
