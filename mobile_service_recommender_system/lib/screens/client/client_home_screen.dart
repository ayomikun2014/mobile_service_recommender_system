import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/models/artisan_model.dart';
import 'package:mobile_service_recommender_system/providers/artisan_provider.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/category_provider.dart';
import 'package:mobile_service_recommender_system/providers/notification_provider.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/artisan_card.dart';
import 'package:mobile_service_recommender_system/widgets/section_header.dart';
import 'package:mobile_service_recommender_system/widgets/tab_icon.dart';
import 'package:mobile_service_recommender_system/widgets/app_drawer.dart';

class ClientHomeScreen extends ConsumerStatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  ConsumerState<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends ConsumerState<ClientHomeScreen> {
  bool _refreshing = false;

  Future<void> _onRefresh() async {
    setState(() => _refreshing = true);
    // Re-read the shared tables rather than just waiting.
    ref.invalidate(artisanListProvider);
    ref.invalidate(categoriesProvider);
    try {
      await ref.read(artisanListProvider.future);
    } catch (_) {
      // A failed refresh should not break the pull gesture.
    }
    if (mounted) setState(() => _refreshing = false);
  }

  Widget _horizontalSection(String title, List<ArtisanModel> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title),
        SizedBox(
          height: 178,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final artisan = items[i];
              return ArtisanCard(
                artisan: artisan,
                onTap: () =>
                    context.push(AppRoutes.artisanDetailPath(artisan.id)),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final artisans = ref.watch(artisansProvider);
    final sortedByRating = [...artisans]
      ..sort((a, b) => b.rating.compareTo(a.rating));
    final sortedByBookings = [...artisans]
      ..sort((a, b) => b.bookingsCount.compareTo(a.bookingsCount));
    final nearby = [...artisans]
      ..sort((a, b) => (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999));

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Text('Home', style: AppTextStyles.titleLarge()),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            icon: TabIcon(
              icon: Icons.notifications_outlined,
              count: ref.watch(unreadNotificationCountProvider),
            ),
            onPressed: () => context.push(AppRoutes.notifications),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (_refreshing) const LinearProgressIndicator(minHeight: 2),
            const SizedBox(height: 8),
            _horizontalSection('Nearby', nearby),
            _horizontalSection('Top Rated', sortedByRating),
            _horizontalSection('Most Booked', sortedByBookings),
            _horizontalSection('Recently Active', artisans),
            _horizontalSection('New Artisans', artisans.reversed.toList()),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
