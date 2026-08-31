import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/providers/artisan_provider.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/notification_provider.dart';
import 'package:mobile_service_recommender_system/providers/ui_providers.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/theme/app_colors.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/booking_card.dart';
import 'package:mobile_service_recommender_system/widgets/rating_stars.dart';
import 'package:mobile_service_recommender_system/widgets/section_header.dart';
import 'package:mobile_service_recommender_system/widgets/tab_icon.dart';
import 'package:mobile_service_recommender_system/widgets/app_drawer.dart';
import 'package:mobile_service_recommender_system/utils/formatters.dart';

class ArtisanHomeScreen extends ConsumerWidget {
  const ArtisanHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider);
    // Genuinely today's work: this used to be "the first 3 accepted bookings",
    // which had nothing to do with the date under a heading that says Today.
    final now = DateTime.now();
    final today = bookings.where((b) {
      final d = b.scheduledAt;
      return d.year == now.year &&
          d.month == now.month &&
          d.day == now.day &&
          b.status != 'cancelled' &&
          b.status != 'rejected';
    }).toList();
    final pending = bookings.where((b) => b.status == 'pending').toList();

    // Artisans previously had no way to reach their notifications.
    final unreadNotifications = ref.watch(unreadNotificationCountProvider);
    // Real profile stats — rating and earnings used to be hardcoded here.
    final me = ref.watch(myArtisanProfileProvider);

    // Whether each figure is still in flight. Without this the cards below
    // render a confident 0.0 rating and 0 earnings while the first fetch is
    // still running, which reads as "you have earned nothing" rather than
    // "not loaded yet".
    final profileLoading = ref.watch(myArtisanProfileAsyncProvider).isLoading;
    final bookingsLoading = ref.watch(bookingsAsyncProvider).isLoading;

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            icon: TabIcon(
              icon: Icons.notifications_outlined,
              count: unreadNotifications,
            ),
            onPressed: () => context.push(AppRoutes.notifications),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, c) {
                final w = (c.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _StatCard(
                      width: w,
                      label: 'Rating',
                      loading: profileLoading,
                      child: RatingStars(
                        rating: me?.averageRating ?? 0,
                        showValue: true,
                      ),
                    ),
                    _StatCard(
                      width: w,
                      label: 'Pending',
                      loading: bookingsLoading,
                      child: Text(
                        '${pending.length}',
                        style: AppTextStyles.headlineMedium(
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                    _StatCard(
                      width: w,
                      label: 'Today',
                      loading: bookingsLoading,
                      child: Text(
                        '${today.length}',
                        style: AppTextStyles.headlineMedium(),
                      ),
                    ),
                    _StatCard(
                      width: w,
                      label: 'Total earnings',
                      loading: profileLoading,
                      child: Text(
                        Formatters.currency(me?.totalEarnings ?? 0),
                        style: AppTextStyles.titleLarge(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      onTap: () => context.push(AppRoutes.earnings),
                    ),
                  ],
                );
              },
            ),
          ),
          SectionHeader(
            title: "Today's bookings",
            actionLabel: 'See all',
            onAction: () => context.go(AppRoutes.artisanJobs),
          ),
          if (today.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'No bookings scheduled for today.',
                style: AppTextStyles.bodyMedium(),
              ),
            )
          else
            ...today.map(
              (b) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: BookingCard(
                  booking: b,
                  onTap: () =>
                      context.push(AppRoutes.bookingDetailPath(b.id)),
                ),
              ),
            ),
          SectionHeader(title: 'Pending requests'),
          ...pending.map(
            (b) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: BookingCard(
                booking: b,
                onTap: () => context.push(AppRoutes.bookingDetailPath(b.id)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.width,
    required this.label,
    required this.child,
    this.onTap,
    this.loading = false,
  });

  final double width;
  final String label;
  final Widget child;
  final VoidCallback? onTap;

  /// Shows a neutral placeholder instead of [child]. A zero that is really
  /// "not loaded yet" is worse than showing nothing.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.labelMedium()),
                const SizedBox(height: 8),
                if (loading)
                  Text(
                    '—',
                    style: AppTextStyles.headlineMedium(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  )
                else
                  child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
