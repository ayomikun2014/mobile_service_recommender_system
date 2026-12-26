import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/providers/admin_provider.dart';
import 'package:mobile_service_recommender_system/providers/ui_providers.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/utils/formatters.dart';
import 'package:mobile_service_recommender_system/widgets/app_drawer.dart';
import 'package:mobile_service_recommender_system/widgets/error_view.dart';

/// Every figure here used to be hardcoded — 1,248 users, $86k revenue and two
/// "chart placeholder" boxes — regardless of what was in the database.
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final stats = ref.watch(adminStatsProvider);
    final artisans = ref.watch(artisansListProvider);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Admin dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.report_outlined),
            onPressed: () => context.push(AppRoutes.adminComplaints),
            tooltip: 'Complaints',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(adminStatsProvider),
        child: ListView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            stats.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Card(
                child: ErrorView.from(
                  e,
                  compact: true,
                  onRetry: () => ref.invalidate(adminStatsProvider),
                ),
              ),
              data: (s) => LayoutBuilder(
                builder: (context, c) {
                  final w = (c.maxWidth - 12) / 2;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _Stat(w, 'Users', '${s.totalUsers}'),
                      _Stat(w, 'Artisans', '${s.totalArtisans}'),
                      _Stat(w, 'Bookings', '${s.totalBookings}'),
                      _Stat(w, 'Revenue', Formatters.currency(s.totalRevenue)),
                      _Stat(w, 'Open complaints', '${s.openComplaints}'),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Text('Artisans by category', style: AppTextStyles.titleLarge()),
            const SizedBox(height: 12),
            _CategoryBreakdown(
              counts: _countByCategory(
                artisans.map((a) => a.categoryName).toList(),
              ),
              tone: scheme,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Map<String, int> _countByCategory(List<String> names) {
    final counts = <String, int>{};
    for (final raw in names) {
      final name = raw.isEmpty ? 'Uncategorised' : raw;
      counts[name] = (counts[name] ?? 0) + 1;
    }
    return counts;
  }
}

/// A plain proportional bar per category — real numbers rather than a
/// placeholder box, and no charting dependency needed.
class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.counts, required this.tone});

  final Map<String, int> counts;
  final ColorScheme tone;

  @override
  Widget build(BuildContext context) {
    if (counts.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Text(
              'No artisans registered yet',
              style: AppTextStyles.bodyMedium(color: tone.outline),
            ),
          ),
        ),
      );
    }

    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final highest = entries.first.value;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (final e in entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 110,
                      child: Text(
                        e.key,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall(),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: highest == 0 ? 0 : e.value / highest,
                          minHeight: 10,
                          backgroundColor: tone.surfaceContainerHighest,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('${e.value}', style: AppTextStyles.labelMedium()),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.width, this.label, this.value);

  final double width;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.labelMedium()),
              const SizedBox(height: 8),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.headlineSmall(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
