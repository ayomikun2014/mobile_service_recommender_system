import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/profile_avatar.dart';

class ClientProfileScreen extends ConsumerWidget {
  const ClientProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // This screen showed a hardcoded "Demo Client" regardless of who was
    // signed in.
    final me = ref.watch(authStateProvider).valueOrNull;
    final name = (me?.fullName.isNotEmpty ?? false)
        ? me!.fullName
        : 'Your profile';
    final email = me?.email ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Column(
              children: [
                ProfileAvatar(name: name, size: 88),
                const SizedBox(height: 12),
                Text(name, style: AppTextStyles.headlineSmall()),
                Text(
                  email,
                  style: AppTextStyles.bodyMedium(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _tile(
            context,
            icon: Icons.edit_outlined,
            title: 'Edit profile',
            onTap: () => context.push(AppRoutes.editProfile),
          ),
          _tile(
            context,
            icon: Icons.favorite_border,
            title: 'Favorites',
            onTap: () => context.push(AppRoutes.favorites),
          ),
          _tile(
            context,
            icon: Icons.settings_outlined,
            title: 'Settings',
            onTap: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
    );
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
