import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mobile_service_recommender_system/models/booking_model.dart';
import 'package:mobile_service_recommender_system/models/user_model.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/providers/ui_providers.dart';
import 'package:mobile_service_recommender_system/theme/app_colors.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/payment_gateway_dialog.dart';
import 'package:mobile_service_recommender_system/widgets/image_gallery.dart';
import 'package:mobile_service_recommender_system/widgets/status_chip.dart';
import 'package:mobile_service_recommender_system/utils/formatters.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';

class BookingDetailScreen extends ConsumerStatefulWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<BookingDetailScreen> createState() =>
      _BookingDetailScreenState();
}

class _BookingDetailScreenState extends ConsumerState<BookingDetailScreen> {
  bool _busy = false;

  String _money(double v) => Formatters.currency(v);

  /// Runs a repository call, showing a spinner and surfacing any failure.
  Future<void> _run(
    Future<void> Function() action,
    String successMessage,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(successMessage)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(AppError.message(e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Prompts for a naira amount.
  Future<double?> _askAmount({
    required String title,
    required String label,
    required String confirmLabel,
    double? initial,
  }) async {
    final controller = TextEditingController(
      text: initial != null && initial > 0 ? initial.toStringAsFixed(0) : '',
    );
    String? error;

    final amount = await showDialog<double>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: label,
              prefixText: '₦ ',
              errorText: error,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final v = double.tryParse(controller.text.trim());
                if (v == null || v < 0) {
                  setDialogState(() => error = 'Enter a valid amount');
                  return;
                }
                Navigator.pop(ctx, v);
              },
              child: Text(confirmLabel),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    return amount;
  }

  @override
  Widget build(BuildContext context) {
    final booking = ref.watch(bookingByIdProvider(widget.bookingId));
    final me = ref.watch(authStateProvider).valueOrNull;

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Booking not found')),
      );
    }

    final serviceLabel = booking.serviceName.isEmpty
        ? 'Service'
        : booking.serviceName;
    final notes = booking.notes;

    return Scaffold(
      appBar: AppBar(title: const Text('Booking details')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      serviceLabel,
                      style: AppTextStyles.headlineSmall(),
                    ),
                  ),
                  StatusChip(status: booking.status),
                ],
              ),
              const SizedBox(height: 24),
              _row(
                Icons.person_outline,
                'Artisan',
                booking.artisanName.isEmpty ? '—' : booking.artisanName,
              ),
              _row(
                Icons.schedule,
                'Scheduled',
                DateFormat.yMMMd().add_jm().format(booking.scheduledAt),
              ),
              _row(
                Icons.location_on_outlined,
                'Address',
                booking.address.isEmpty ? '—' : booking.address,
              ),
              _row(Icons.payments_outlined, 'Price', _money(booking.amountDue)),
              if (notes != null && notes.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Notes', style: AppTextStyles.titleSmall()),
                Text(notes, style: AppTextStyles.bodyMedium()),
              ],
              // Photos sit as the last detail row before the status/payment
              // section. Tap a thumbnail to view it full screen.
              if (booking.images.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  booking.images.length == 1
                      ? 'Photo'
                      : '${booking.images.length} Photos',
                  style: AppTextStyles.titleSmall(),
                ),
                const SizedBox(height: 8),
                ImageThumbRow(
                  urls: booking.images,
                  size: 100,
                  heroPrefix: 'booking-${booking.id}',
                ),
              ],
              const SizedBox(height: 24),
              _paymentSection(booking, me),
              const SizedBox(height: 16),
              _statusActions(booking, me),
            ],
          ),
          if (_busy)
            const Positioned.fill(
              child: ColoredBox(
                color: Color(0x33000000),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }

  /// Moving the job along. ArtisanLink had no status actions at all, so an
  /// artisan could see a booking but never accept, start or complete it — the
  /// only way to progress one was to open the companion app.
  Widget _statusActions(BookingModel booking, UserModel? me) {
    if (me == null) return const SizedBox.shrink();
    if (booking.status == 'cancelled' ||
        booking.status == 'rejected' ||
        booking.status == 'completed') {
      return const SizedBox.shrink();
    }

    final isClient = me.uid == booking.clientId;
    final isArtisan = me.uid == booking.artisanId;
    final buttons = <Widget>[];

    if (isArtisan && booking.status == 'pending') {
      buttons.add(
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _updateStatus(booking, accept: true),
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Accept'),
          ),
        ),
      );
      buttons.add(const SizedBox(width: 12));
      buttons.add(
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _updateStatus(booking, reject: true),
            icon: const Icon(Icons.close_rounded, size: 18),
            label: const Text('Decline'),
          ),
        ),
      );
    } else if (isArtisan && booking.status == 'accepted') {
      buttons.add(
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _updateStatus(booking, start: true),
            icon: const Icon(Icons.play_arrow_rounded, size: 18),
            label: const Text('Start job'),
          ),
        ),
      );
    } else if (isArtisan && booking.status == 'in_progress') {
      buttons.add(
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _updateStatus(booking, complete: true),
            icon: const Icon(Icons.done_all_rounded, size: 18),
            label: const Text('Mark complete'),
          ),
        ),
      );
    }

    // Paid bookings are no longer cancellable — see canClientCancel.
    if (isClient && booking.canClientCancel) {
      if (buttons.isNotEmpty) buttons.add(const SizedBox(width: 12));
      buttons.add(
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _updateStatus(booking, cancel: true),
            icon: const Icon(Icons.cancel_outlined, size: 18),
            label: const Text('Cancel booking'),
          ),
        ),
      );
    }

    if (buttons.isEmpty) return const SizedBox.shrink();
    return Row(children: buttons);
  }

  Future<void> _updateStatus(
    BookingModel booking, {
    bool accept = false,
    bool reject = false,
    bool start = false,
    bool complete = false,
    bool cancel = false,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(bookingRepositoryProvider);
    setState(() => _busy = true);
    try {
      String done;
      if (accept) {
        await repo.accept(booking.id);
        done = 'Booking accepted';
      } else if (reject) {
        await repo.reject(booking.id);
        done = 'Booking declined';
      } else if (start) {
        await repo.startProgress(booking.id);
        done = 'Job started';
      } else if (complete) {
        await repo.complete(booking.id);
        done = 'Job marked complete';
      } else {
        await repo.cancel(booking.id);
        done = 'Booking cancelled';
      }
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(done)));
    } catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Could not update: ${AppError.message(e)}')),
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Price and payment state, plus whatever this user can do about it.
  Widget _paymentSection(BookingModel booking, UserModel? me) {
    if (me == null || booking.price <= 0) return const SizedBox.shrink();
    if (booking.status == 'cancelled' || booking.status == 'rejected') {
      return const SizedBox.shrink();
    }

    final isClient = me.uid == booking.clientId;
    final isArtisan = me.uid == booking.artisanId;
    final proposal = booking.proposedPrice;

    Color tone;
    IconData icon;
    String heading;
    if (booking.isPaid) {
      tone = AppColors.success;
      icon = Icons.verified_rounded;
      heading = 'Paid';
    } else if (booking.isAwaitingPaymentConfirmation) {
      tone = AppColors.warning;
      icon = Icons.hourglass_top_rounded;
      heading = 'Awaiting payment confirmation';
    } else if (proposal != null) {
      tone = AppColors.warning;
      icon = Icons.price_change_rounded;
      heading = 'Price change requested';
    } else {
      tone = AppColors.primary;
      icon = Icons.payments_rounded;
      heading = 'Payment due';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tone.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: tone),
              const SizedBox(width: 10),
              Expanded(child: Text(heading, style: AppTextStyles.titleSmall())),
              Text(
                _money(booking.amountDue),
                style: AppTextStyles.titleMedium(),
              ),
            ],
          ),
          if (proposal != null) ...[
            const SizedBox(height: 10),
            Text(
              'Agreed price: ${_money(booking.price)}',
              style: AppTextStyles.caption(),
            ),
            // Either side can propose. This was hardcoded to "Client
            // proposes", so an artisan's own offer was attributed to the
            // client, directly above a line saying the client had yet to
            // respond to it.
            Text(
              booking.proposedPriceBy == me.uid
                  ? 'You propose: ${_money(proposal)}'
                  : '${isClient ? 'The artisan' : 'The client'} proposes: '
                        '${_money(proposal)}',
              style: AppTextStyles.titleSmall(),
            ),
          ],
          if (booking.isPaid && booking.paymentMethod != null) ...[
            const SizedBox(height: 6),
            Text(
              booking.paidWithCash ? 'Paid in cash' : 'Paid online',
              style: AppTextStyles.caption(),
            ),
          ],
          const SizedBox(height: 14),

          // ── Price negotiation, either direction ────────────────────────
          if (proposal != null && booking.canRenegotiatePrice)
            _negotiation(booking, me, isClient),

          // ── Client ─────────────────────────────────────────────────────
          if (isClient && booking.isAwaitingPaymentConfirmation)
            Text(
              'Waiting for the artisan to confirm your payment.',
              style: AppTextStyles.caption(),
            ),
          if (isClient && booking.canClientPay)
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _startPayment(booking, me),
                    icon: const Icon(Icons.lock_rounded, size: 16),
                    label: const Text('Pay now'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _proposePrice(booking, me),
                    child: const Text('Change price'),
                  ),
                ),
              ],
            )
          else if (isClient &&
              booking.canClientProposePrice &&
              proposal == null)
            OutlinedButton(
              onPressed: () => _proposePrice(booking, me),
              child: const Text('Change price'),
            ),

          // ── Artisan ────────────────────────────────────────────────────
          if (isArtisan && booking.needsArtisanCashConfirmation)
            FilledButton.icon(
              onPressed: () => _confirmCash(booking, me),
              icon: const Icon(Icons.price_check_rounded, size: 16),
              label: const Text('Confirm cash received'),
            ),
          if (isArtisan && booking.isUnpaid && proposal == null)
            Text(
              'Waiting for the client to pay.',
              style: AppTextStyles.caption(),
            ),
        ],
      ),
    );
  }

  /// The open price offer, shown to both sides.
  ///
  /// Whoever did not make the current offer gets to approve it, decline it, or
  /// counter with their own — and a counter goes back to the other party for
  /// approval, so the two can settle without leaving the screen. Previously
  /// only the client could ever propose and only the artisan could ever
  /// answer, so an artisan who wanted a different figure had no way to say so.
  Widget _negotiation(BookingModel booking, UserModel? me, bool isClient) {
    final proposal = booking.proposedPrice;
    if (proposal == null || me == null) return const SizedBox.shrink();

    final iProposed = booking.proposedPriceBy == me.uid;
    final otherParty = isClient ? 'artisan' : 'client';

    if (iProposed) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          'Waiting for the $otherParty to respond to your '
          '${_money(proposal)} offer.',
          style: AppTextStyles.caption(),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'The $otherParty proposed ${_money(proposal)}.',
          style: AppTextStyles.caption(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: () => _run(
                  () => ref
                      .read(bookingRepositoryProvider)
                      .acceptProposedPrice(booking.id),
                  'New price approved',
                ),
                child: const Text('Approve'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: () => _run(
                  () => ref
                      .read(bookingRepositoryProvider)
                      .declineProposedPrice(booking.id),
                  'Kept the original price',
                ),
                child: const Text('Decline'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _counterPrice(booking, me, proposal),
          icon: const Icon(Icons.edit_outlined, size: 16),
          label: const Text('Update price'),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  /// Replaces the open offer with your own figure, which the other side then
  /// has to approve.
  Future<void> _counterPrice(
    BookingModel booking,
    UserModel me,
    double current,
  ) async {
    final amount = await _askAmount(
      title: 'Update the price',
      label: 'Your price',
      confirmLabel: 'Send for approval',
      initial: current,
    );
    if (amount == null || !mounted) return;

    await _run(
      () => ref
          .read(bookingRepositoryProvider)
          .proposePrice(booking.id, amount: amount, proposedBy: me.uid),
      'Price sent for approval',
    );
  }

  Future<void> _proposePrice(BookingModel booking, UserModel me) async {
    final amount = await _askAmount(
      title: 'Propose a different price',
      label: 'Your price',
      confirmLabel: 'Send to artisan',
      initial: booking.price,
    );
    if (amount == null || !mounted) return;

    await _run(
      () => ref
          .read(bookingRepositoryProvider)
          .proposePrice(booking.id, amount: amount, proposedBy: me.uid),
      'Price sent — waiting for the artisan to approve',
    );
  }

  Future<void> _startPayment(BookingModel booking, UserModel me) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      constraints: BoxConstraints(
        minWidth: MediaQuery.sizeOf(context).width,
        maxWidth: MediaQuery.sizeOf(context).width,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'How would you like to pay?',
                      style: AppTextStyles.titleMedium(),
                    ),
                  ),
                  Text(
                    _money(booking.amountDue),
                    style: AppTextStyles.titleMedium(),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.credit_card_rounded),
              title: const Text('Pay online'),
              subtitle: const Text('Card, bank transfer or OTP'),
              onTap: () => Navigator.pop(ctx, 'online'),
            ),
            ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: const Text('Cash'),
              subtitle: const Text('Cash on completion or manual transfer'),
              onTap: () => Navigator.pop(ctx, 'cash'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;

    if (choice == 'cash') {
      await _run(
        () => ref
            .read(bookingRepositoryProvider)
            .recordPayment(
              booking.id,
              method: 'cash',
              amount: booking.amountDue,
            ),
        'Marked as cash — the artisan will confirm it',
      );
      return;
    }

    // Online: load the artisan so the Transfer tab can show bank details.
    final artisan = await ref
        .read(artisanRepositoryProvider)
        .getById(booking.artisanId);
    if (!mounted) return;

    final result = await PaymentGatewayDialog.show(
      context,
      amount: booking.amountDue,
      email: me.email,
      artisan: artisan,
    );
    if (result == null || !mounted) return;

    await _run(
      () => ref
          .read(bookingRepositoryProvider)
          .recordPayment(
            booking.id,
            method: result.method,
            channel: result.channel,
            amount: booking.amountDue,
          ),
      'Payment successful',
    );
  }

  Future<void> _confirmCash(BookingModel booking, UserModel me) async {
    final amount = await _askAmount(
      title: 'Confirm cash received',
      label: 'Amount received',
      confirmLabel: 'Confirm payment',
      initial: booking.amountDue,
    );
    if (amount == null || !mounted) return;

    await _run(
      () => ref
          .read(bookingRepositoryProvider)
          .confirmCashPayment(booking.id, amount: amount, confirmedBy: me.uid),
      'Payment confirmed',
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.labelMedium()),
                Text(value, style: AppTextStyles.bodyLarge()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
