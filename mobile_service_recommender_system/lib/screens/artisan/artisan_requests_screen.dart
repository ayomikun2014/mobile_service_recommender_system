import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/constants/app_constants.dart';
import 'package:mobile_service_recommender_system/models/booking_model.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/providers/ui_providers.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';
import 'package:mobile_service_recommender_system/utils/formatters.dart';
import 'package:mobile_service_recommender_system/widgets/app_button.dart';
import 'package:mobile_service_recommender_system/widgets/empty_state.dart';

class ArtisanRequestsScreen extends ConsumerWidget {
  const ArtisanRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Reschedules need the artisan's answer just as much as a new request, and
    // they appear in no other list.
    final pending = ref
        .watch(bookingsProvider)
        .where((b) => b.status == 'pending' || b.status == 'rescheduled')
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Requests')),
      body: pending.isEmpty
          ? const EmptyState(
              title: 'No pending requests',
              message: 'New booking requests will appear here.',
              icon: Icons.inbox_outlined,
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: pending.length,
              itemBuilder: (_, i) => _RequestCard(booking: pending[i]),
            ),
    );
  }
}

class _RequestCard extends ConsumerStatefulWidget {
  const _RequestCard({required this.booking});

  final BookingModel booking;

  @override
  ConsumerState<_RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends ConsumerState<_RequestCard> {
  bool _busy = false;

  /// Accepting used to leave `price` at zero, so the client landed on a
  /// booking with nothing to pay and no way to pay it. The artisan now quotes
  /// the job as part of accepting it, and the price is written before the
  /// acceptance so the client's notification arrives with a figure attached.
  ///
  /// A reschedule is only a time change on a job whose price was already
  /// agreed, so it is accepted as-is rather than reopening the quote — asking
  /// again invites an accidental edit to a settled figure. An unpriced one is
  /// still quoted, or the client is left unable to pay.
  Future<void> _accept() async {
    final booking = widget.booking;
    final isReschedule =
        booking.status == AppConstants.bookingStatusRescheduled;
    final needsPrice = !isReschedule || booking.price <= 0;

    final double? quoted = needsPrice
        ? await _askAmount(initial: booking.price)
        : null;
    if (needsPrice && (quoted == null || !mounted)) return;

    await _run(
      () async {
        final repo = ref.read(bookingRepositoryProvider);
        if (quoted != null) await repo.setPrice(booking.id, quoted);
        await repo.accept(booking.id);
      },
      quoted != null
          ? 'Booking accepted at ${Formatters.currency(quoted)}.'
          : 'Reschedule accepted.',
    );
  }

  Future<void> _reject() => _run(
    () => ref.read(bookingRepositoryProvider).reject(widget.booking.id),
    'Booking rejected.',
  );

  Future<void> _run(Future<void> Function() action, String done) async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      if (mounted) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(done)));
      }
    } catch (e) {
      if (mounted) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(AppError.message(e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Asks the artisan what the job costs. Returns null if they backed out, so
  /// cancelling the dialog cancels the acceptance too.
  Future<double?> _askAmount({double? initial}) {
    final controller = TextEditingController(
      text: initial != null && initial > 0 ? initial.toStringAsFixed(0) : '',
    );
    String? error;

    return showDialog<double>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Set your price'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'The client pays this amount for '
                '${widget.booking.serviceName.isEmpty ? 'this job' : widget.booking.serviceName}.',
                style: AppTextStyles.bodySmall(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₦ ',
                  errorText: error,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final v = double.tryParse(controller.text.trim());
                // A zero price would leave the client unable to pay, which is
                // the bug this dialog exists to prevent.
                if (v == null || v <= 0) {
                  setDialogState(
                    () => error = 'Enter an amount greater than zero',
                  );
                  return;
                }
                Navigator.pop(ctx, v);
              },
              child: const Text('Accept booking'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        // The artisan has to know the scope before quoting it, so the whole
        // card opens the full booking — notes, photos, address and schedule.
        onTap: () => context.push(AppRoutes.bookingDetailPath(b.id)),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      b.serviceName.isEmpty ? 'Service request' : b.serviceName,
                      style: AppTextStyles.titleMedium(),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: scheme.outline),
                ],
              ),
              const SizedBox(height: 8),
              _line(
                Icons.person_outline,
                b.clientName.isEmpty ? 'Client' : b.clientName,
              ),
              _line(Icons.schedule, Formatters.dateTime(b.scheduledDate)),
              _line(
                Icons.place_outlined,
                b.address.isEmpty ? 'Address on file' : b.address,
              ),
              if (b.description.isNotEmpty)
                _line(Icons.notes_outlined, b.description),
              const SizedBox(height: 8),
              Text(
                'Tap to see the full job before you quote.',
                style: AppTextStyles.caption(color: scheme.outline),
              ),
              const SizedBox(height: 16),
              if (_busy)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Reject',
                        variant: AppButtonVariant.outline,
                        onPressed: _reject,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(label: 'Accept', onPressed: _accept),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _line(IconData icon, String text) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: scheme.outline),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppTextStyles.bodySmall())),
        ],
      ),
    );
  }
}
