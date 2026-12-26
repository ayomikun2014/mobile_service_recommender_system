import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/models/artisan_model.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/profile_avatar.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';

class ArtisanProfileScreen extends ConsumerStatefulWidget {
  const ArtisanProfileScreen({super.key});

  @override
  ConsumerState<ArtisanProfileScreen> createState() =>
      _ArtisanProfileScreenState();
}

class _ArtisanProfileScreenState extends ConsumerState<ArtisanProfileScreen> {
  ArtisanModel? _artisan;
  bool _available = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final me = ref.read(authStateProvider).valueOrNull;
    if (me == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final artisan = await ref.read(artisanRepositoryProvider).getById(me.uid);
      if (mounted) {
        setState(() {
          _artisan = artisan;
          _available = artisan?.isAvailable ?? true;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _setAvailable(bool value) async {
    final me = ref.read(authStateProvider).valueOrNull;
    if (me == null) return;

    final previous = _available;
    setState(() => _available = value);
    try {
      await ref.read(artisanRepositoryProvider).setAvailability(me.uid, value);
    } catch (e) {
      if (!mounted) return;
      setState(() => _available = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not update availability: ${AppError.message(e)}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(authStateProvider).valueOrNull;
    final artisan = _artisan;

    final name = (artisan?.businessName.isNotEmpty ?? false)
        ? artisan!.businessName
        : (me?.fullName ?? 'Artisan');
    final trade = (artisan?.categories.isNotEmpty ?? false)
        ? artisan!.categories.first
        : 'Service provider';
    final verified = artisan?.isVerified == true
        ? 'Verified'
        : 'Pending verification';

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Column(
                children: [
                  ProfileAvatar(
                    name: name,
                    imageUrl: me?.photoUrl ?? artisan?.logoUrl,
                    size: 88,
                  ),
                  const SizedBox(height: 12),
                  Text(name, style: AppTextStyles.headlineSmall()),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else
                    Text(
                      '$trade · $verified',
                      style: AppTextStyles.bodyMedium(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SwitchListTile(
              title: const Text('Available for bookings'),
              subtitle: const Text('Clients can request your services'),
              value: _available,
              onChanged: _loading ? null : _setAvailable,
            ),
            ListTile(
              leading: const Icon(Icons.storefront_outlined),
              title: const Text('Edit business profile'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.editProfile),
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_outlined),
              title: const Text('Bank details'),
              subtitle: const Text('Where your payouts are sent'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.artisanBank),
            ),
            ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: const Text('Earnings'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.earnings),
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.settings),
            ),
          ],
        ),
      ),
    );
  }
}
