import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mobile_service_recommender_system/providers/ui_providers.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/empty_state.dart';
import 'package:mobile_service_recommender_system/utils/formatters.dart';

class EarningsScreen extends ConsumerWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Settled jobs only — the running total is credited when a payment
    // settles, so this list is what makes it up.
    final paid = ref
        .watch(bookingsProvider)
        .where((b) => b.isPaid)
        .toList()
      ..sort((a, b) =>
          (b.paidAt ?? b.updatedAt).compareTo(a.paidAt ?? a.updatedAt));

    return Scaffold(
      appBar: AppBar(title: const Text('Earnings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total earned', style: AppTextStyles.labelLarge()),
                  const SizedBox(height: 8),
                  Text(
                    // Summed from the very list below, so the headline and
                    // the payments under it can never disagree. This used to
                    // read `artisans.total_earnings`, a denormalised column
                    // that had drifted from the settled payments by 35,000.
                    Formatters.currency(
                      paid.fold<double>(0, (sum, b) => sum + b.amountDue),
                    ),
                    style: AppTextStyles.displaySmall(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${paid.length} paid ${paid.length == 1 ? 'job' : 'jobs'}',
                    style: AppTextStyles.caption(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Recent payments', style: AppTextStyles.titleLarge()),
          const SizedBox(height: 8),
          if (paid.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: EmptyState(
                title: 'No payments yet',
                message: 'Payments appear here once a client has paid you.',
                icon: Icons.payments_outlined,
              ),
            )
          else
            ...paid.map(
              (b) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  b.paidWithCash
                      ? Icons.payments_outlined
                      : Icons.credit_card_rounded,
                ),
                title: Text(
                    b.serviceName.isEmpty ? 'Service' : b.serviceName),
                subtitle: Text(
                  '${b.clientName.isEmpty ? 'Client' : b.clientName} · '
                  '${b.paidWithCash ? 'Cash' : 'Online'}'
                  '${b.paidAt != null ? ' · ${DateFormat.yMMMd().format(b.paidAt!)}' : ''}',
                ),
                trailing: Text(
                  Formatters.currency(b.amountDue),
                  style: AppTextStyles.titleSmall(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
