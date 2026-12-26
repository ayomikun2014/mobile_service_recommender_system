import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_service_recommender_system/models/artisan_model.dart';
import 'package:mobile_service_recommender_system/theme/app_colors.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/utils/formatters.dart';

/// Result handed back when the client completes checkout.
class PaymentResult {
  const PaymentResult({required this.method, this.channel});

  final String method;
  final String? channel;
}

/// Simulated payment gateway laid out like a hosted checkout: channels down
/// the left, the selected channel's form on the right. Nothing is charged —
/// any well-formed input succeeds.
class PaymentGatewayDialog extends StatefulWidget {
  const PaymentGatewayDialog({
    super.key,
    required this.amount,
    required this.email,
    this.artisan,
  });

  final double amount;
  final String email;
  final ArtisanModel? artisan;

  static Future<PaymentResult?> show(
    BuildContext context, {
    required double amount,
    required String email,
    ArtisanModel? artisan,
  }) {
    return showDialog<PaymentResult>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          PaymentGatewayDialog(amount: amount, email: email, artisan: artisan),
    );
  }

  @override
  State<PaymentGatewayDialog> createState() => _PaymentGatewayDialogState();
}

class _PaymentGatewayDialogState extends State<PaymentGatewayDialog> {
  static const _card = 'card';
  static const _transfer = 'transfer';
  static const _otp = 'otp';

  String _channel = _card;
  bool _processing = false;

  final _cardNumber = TextEditingController();
  final _cardExpiry = TextEditingController();
  final _cardCvv = TextEditingController();
  final _otpCode = TextEditingController();

  late final String _reference;
  late final String _transferCode;

  @override
  void initState() {
    super.initState();
    final rand = Random();
    _reference = 'AL-${List.generate(8, (_) => rand.nextInt(10)).join()}';
    _transferCode = 'PAY-${List.generate(6, (_) => rand.nextInt(10)).join()}';
  }

  @override
  void dispose() {
    _cardNumber.dispose();
    _cardExpiry.dispose();
    _cardCvv.dispose();
    _otpCode.dispose();
    super.dispose();
  }

  String get _amountLabel => Formatters.currency(widget.amount);

  bool get _canPay {
    switch (_channel) {
      case _card:
        return _cardNumber.text.trim().isNotEmpty &&
            _cardExpiry.text.trim().isNotEmpty &&
            _cardCvv.text.trim().isNotEmpty;
      case _otp:
        return _otpCode.text.trim().isNotEmpty;
      case _transfer:
        return true;
      default:
        return false;
    }
  }

  Future<void> _pay() async {
    if (!_canPay || _processing) return;
    setState(() => _processing = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    Navigator.pop(context, PaymentResult(method: 'online', channel: _channel));
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 640;

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _header(),
            const Divider(height: 1),
            Expanded(
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(width: 190, child: _channelList()),
                        const VerticalDivider(width: 1),
                        Expanded(child: _channelForm()),
                      ],
                    )
                  : Column(
                      children: [
                        SizedBox(
                          height: 76,
                          child: _channelList(horizontal: true),
                        ),
                        const Divider(height: 1),
                        Expanded(child: _channelForm()),
                      ],
                    ),
            ),
            const Divider(height: 1),
            _footer(),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.lock_rounded,
              size: 18,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.email,
                  style: AppTextStyles.caption(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text('Pay $_amountLabel', style: AppTextStyles.titleMedium()),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Cancel payment',
            icon: const Icon(Icons.close_rounded),
            onPressed: _processing ? null : () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _channelList({bool horizontal = false}) {
    const channels = [
      (_card, 'Card', Icons.credit_card_rounded),
      (_transfer, 'Transfer', Icons.account_balance_rounded),
      (_otp, 'OTP / USSD', Icons.dialpad_rounded),
    ];

    final tiles = channels
        .map(
          (c) => _ChannelTile(
            label: c.$2,
            icon: c.$3,
            selected: _channel == c.$1,
            horizontal: horizontal,
            onTap: _processing ? null : () => setState(() => _channel = c.$1),
          ),
        )
        .toList();

    return horizontal
        ? ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            children: tiles,
          )
        : ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: tiles,
          );
  }

  Widget _channelForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: switch (_channel) {
        _card => _cardForm(),
        _transfer => _transferForm(),
        _ => _otpForm(),
      },
    );
  }

  Widget _cardForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Card details', style: AppTextStyles.titleSmall()),
        const SizedBox(height: 12),
        TextField(
          controller: _cardNumber,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(19),
          ],
          decoration: const InputDecoration(
            labelText: 'Card number',
            hintText: '0000 0000 0000 0000',
            prefixIcon: Icon(Icons.credit_card_rounded),
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _cardExpiry,
                keyboardType: TextInputType.datetime,
                inputFormatters: [LengthLimitingTextInputFormatter(5)],
                decoration: const InputDecoration(
                  labelText: 'Expiry',
                  hintText: 'MM/YY',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _cardCvv,
                keyboardType: TextInputType.number,
                obscureText: true,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                decoration: const InputDecoration(
                  labelText: 'CVV',
                  hintText: '123',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _notice(
          'Your card details are encrypted and never stored on the device.',
        ),
      ],
    );
  }

  Widget _transferForm() {
    final artisan = widget.artisan;
    final hasBank = artisan?.hasBankDetails ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bank transfer', style: AppTextStyles.titleSmall()),
        const SizedBox(height: 4),
        Text(
          'Send exactly $_amountLabel to the account below.',
          style: AppTextStyles.caption(),
        ),
        const SizedBox(height: 14),
        if (!hasBank)
          _notice(
            'This artisan has not added bank details yet. Choose Card, OTP, '
            'or pay with cash instead.',
            isWarning: true,
          )
        else ...[
          _detailRow('Bank', artisan!.bankName),
          _detailRow(
            'Account number',
            artisan.bankAccountNumber,
            copyable: true,
          ),
          _detailRow(
            'Account name',
            artisan.bankAccountName.isNotEmpty
                ? artisan.bankAccountName
                : artisan.businessName,
          ),
          _detailRow('Amount', _amountLabel),
          _detailRow('Reference code', _transferCode, copyable: true),
          const SizedBox(height: 12),
          _notice(
            'Quote $_transferCode so the artisan can match the payment to this '
            'booking. Tap "Pay" once you have sent it.',
          ),
        ],
      ],
    );
  }

  Widget _otpForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('OTP / USSD', style: AppTextStyles.titleSmall()),
        const SizedBox(height: 4),
        Text(
          'Dial *000*$_transferCode# then enter the code you receive.',
          style: AppTextStyles.caption(),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _otpCode,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          decoration: const InputDecoration(
            labelText: 'One-time password',
            hintText: '123456',
            prefixIcon: Icon(Icons.password_rounded),
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        _notice('Enter the code from your banking app to authorise.'),
      ],
    );
  }

  Widget _detailRow(String label, String value, {bool copyable = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: AppTextStyles.caption()),
          ),
          Expanded(child: Text(value, style: AppTextStyles.titleSmall())),
          if (copyable)
            IconButton(
              tooltip: 'Copy',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.copy_rounded, size: 16),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('$label copied')));
              },
            ),
        ],
      ),
    );
  }

  Widget _notice(String text, {bool isWarning = false}) {
    final color = isWarning ? AppColors.warning : AppColors.primary;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isWarning ? Icons.warning_amber_rounded : Icons.info_outline,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppTextStyles.caption())),
        ],
      ),
    );
  }

  Widget _footer() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Text('Ref: $_reference', style: AppTextStyles.caption()),
          ),
          FilledButton.icon(
            onPressed: (_canPay && !_processing) ? _pay : null,
            icon: _processing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.lock_rounded, size: 16),
            label: Text(_processing ? 'Processing…' : 'Pay $_amountLabel'),
          ),
        ],
      ),
    );
  }
}

class _ChannelTile extends StatelessWidget {
  const _ChannelTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.horizontal = false,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: horizontal
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 10)
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        margin: horizontal ? const EdgeInsets.only(right: 8) : EdgeInsets.zero,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(horizontal ? 10 : 0),
          border: horizontal
              ? Border.all(
                  color: selected
                      ? AppColors.primary
                      : Theme.of(context).dividerColor,
                )
              : Border(
                  left: BorderSide(
                    width: 3,
                    color: selected ? AppColors.primary : Colors.transparent,
                  ),
                ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? AppColors.primary : Theme.of(context).hintColor,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: selected
                  ? AppTextStyles.titleSmall(color: AppColors.primary)
                  : AppTextStyles.bodyMedium(),
            ),
          ],
        ),
      ),
    );
  }
}
