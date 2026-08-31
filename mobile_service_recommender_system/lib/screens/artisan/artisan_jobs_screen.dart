import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/models/booking_model.dart';
import 'package:mobile_service_recommender_system/providers/ui_providers.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/widgets/booking_card.dart';
import 'package:mobile_service_recommender_system/widgets/empty_state.dart';
import 'package:mobile_service_recommender_system/widgets/unpaid_tab_label.dart';

/// The artisan's jobs, split the way the client's bookings are.
///
/// This was one flat list, and it filtered on `'inProgress'` — a value the
/// shared column never holds — so started jobs vanished from it entirely.
class ArtisanJobsScreen extends ConsumerWidget {
  const ArtisanJobsScreen({super.key});

  static const _active = {'accepted', 'in_progress', 'rescheduled'};
  static const _finished = {'completed', 'cancelled', 'rejected'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider);
    final active = bookings.where((b) => _active.contains(b.status)).toList();
    final done = bookings.where((b) => _finished.contains(b.status)).toList();
    // Work you have finished but not been paid for.
    final unpaid = ref.watch(unsettledBookingsProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Jobs'),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Active (${active.length})'),
              Tab(text: 'Completed (${done.length})'),
              Tab(child: UnpaidTabLabel(count: unpaid.length)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _JobList(
              jobs: active,
              emptyTitle: 'No active jobs',
              emptyMessage: 'Jobs you have accepted will appear here.',
            ),
            _JobList(
              jobs: done,
              emptyTitle: 'Nothing completed yet',
              emptyMessage: 'Finished and closed jobs will appear here.',
            ),
            _JobList(
              jobs: unpaid,
              emptyTitle: 'Nothing outstanding',
              emptyMessage:
                  'Jobs you have completed but not been paid for appear here.',
              emptyIcon: Icons.payments_outlined,
            ),
          ],
        ),
      ),
    );
  }
}

class _JobList extends StatelessWidget {
  const _JobList({
    required this.jobs,
    required this.emptyTitle,
    required this.emptyMessage,
    this.emptyIcon = Icons.work_off_outlined,
  });

  final List<BookingModel> jobs;
  final String emptyTitle;
  final String emptyMessage;
  final IconData emptyIcon;

  @override
  Widget build(BuildContext context) {
    if (jobs.isEmpty) {
      return EmptyState(
        title: emptyTitle,
        message: emptyMessage,
        icon: emptyIcon,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: jobs.length,
      itemBuilder: (_, i) => BookingCard(
        booking: jobs[i],
        onTap: () => context.push(AppRoutes.bookingDetailPath(jobs[i].id)),
      ),
    );
  }
}
