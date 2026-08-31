import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/models/booking_model.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/ui_providers.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/widgets/booking_card.dart';
import 'package:mobile_service_recommender_system/widgets/empty_state.dart';
import 'package:mobile_service_recommender_system/widgets/unpaid_tab_label.dart';

class ClientBookingsScreen extends ConsumerWidget {
  const ClientBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider);
    final unpaid = ref.watch(unsettledBookingCountProvider);

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Bookings'),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              const Tab(text: 'All'),
              const Tab(text: 'Pending'),
              const Tab(text: 'Active'),
              const Tab(text: 'Completed'),
              Tab(child: UnpaidTabLabel(count: unpaid)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _BookingList(
              bookings: bookings,
              filter: (_) => true,
            ),
            _BookingList(
              bookings: bookings,
              filter: (s) => s == 'pending',
            ),
            _BookingList(
              bookings: bookings,
              filter: (s) =>
                  s == 'accepted' || s == 'in_progress' || s == 'rescheduled',
            ),
            _BookingList(
              bookings: bookings,
              filter: (s) =>
                  s == 'completed' ||
                  s == 'cancelled' ||
                  s == 'rejected',
            ),
            // Completed work you still owe for.
            _BookingList(
              bookings: bookings.where((b) => b.awaitsPaymentSettlement).toList(),
              filter: (_) => true,
              emptyTitle: 'Nothing outstanding',
              emptyMessage: 'Completed jobs awaiting payment appear here.',
              emptyIcon: Icons.payments_outlined,
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList({
    required this.bookings,
    required this.filter,
    this.emptyTitle = 'No bookings',
    this.emptyMessage = 'Your bookings in this category will appear here.',
    this.emptyIcon = Icons.event_busy_outlined,
  });

  final List<BookingModel> bookings;
  final bool Function(String status) filter;
  final String emptyTitle;
  final String emptyMessage;
  final IconData emptyIcon;

  @override
  Widget build(BuildContext context) {
    final filtered =
        bookings.where((b) => filter(b.status)).toList();
    if (filtered.isEmpty) {
      return EmptyState(
        title: emptyTitle,
        message: emptyMessage,
        icon: emptyIcon,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (_, i) {
        final booking = filtered[i];
        return BookingCard(
          booking: booking,
          onTap: () => context.push(AppRoutes.bookingDetailPath(booking.id)),
        );
      },
    );
  }
}
