import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_recommender_system/models/artisan_model.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/app_button.dart';
import 'package:mobile_service_recommender_system/widgets/app_text_field.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';

/// Where an artisan records the account their payouts go to.
///
/// ArtisanLink had nowhere to enter bank details at all, even though the
/// shared `artisans` table has carried the columns all along — so an artisan
/// registered here could be paid only if they also used the companion app.
class BankDetailsScreen extends ConsumerStatefulWidget {
  const BankDetailsScreen({super.key});

  @override
  ConsumerState<BankDetailsScreen> createState() => _BankDetailsScreenState();
}

class _BankDetailsScreenState extends ConsumerState<BankDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bankName = TextEditingController();
  final _accountNumber = TextEditingController();
  final _accountName = TextEditingController();

  ArtisanModel? _artisan;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _bankName.dispose();
    _accountNumber.dispose();
    _accountName.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final me = ref.read(authStateProvider).valueOrNull;
    if (me == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final artisan = await ref.read(artisanRepositoryProvider).getById(me.uid);
      if (!mounted) return;
      setState(() {
        _artisan = artisan;
        _bankName.text = artisan?.bankName ?? '';
        _accountNumber.text = artisan?.bankAccountNumber ?? '';
        _accountName.text = artisan?.bankAccountName ?? '';
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please check the highlighted fields and try again.')));
      return;
    }

    final artisan = _artisan;
    if (artisan == null) return;
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _saving = true);
    try {
      await ref.read(artisanRepositoryProvider).update(
            artisan.copyWith(
              bankName: _bankName.text.trim(),
              bankAccountNumber: _accountNumber.text.trim(),
              bankAccountName: _accountName.text.trim(),
            ),
          );
      if (!mounted) return;
      messenger.showSnackBar(
          const SnackBar(content: Text('Bank details saved')));
      Navigator.of(context).maybePop();
    } catch (e) {
      messenger.showSnackBar(SnackBar(
          content: Text(
              'Could not save: ${AppError.message(e)}')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bank details')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _artisan == null
              ? const Center(child: Text('Artisan profile not found'))
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Text('Where you get paid',
                          style: AppTextStyles.headlineSmall()),
                      const SizedBox(height: 8),
                      Text(
                        'Used to settle completed jobs. Only you and the '
                        'administrators can see this.',
                        style: AppTextStyles.bodyMedium(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppTextField(
                        controller: _bankName,
                        label: 'Bank name',
                        hint: 'e.g. First Bank',
                        prefixIcon: const Icon(Icons.account_balance_outlined),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter your bank name'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _accountNumber,
                        label: 'Account number',
                        hint: '10 digits',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        prefixIcon: const Icon(Icons.numbers_outlined),
                        validator: (v) {
                          final t = (v ?? '').trim();
                          if (t.isEmpty) return 'Enter your account number';
                          if (t.length != 10) {
                            return 'A Nigerian account number is 10 digits';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _accountName,
                        label: 'Account name',
                        hint: 'Name exactly as it appears on the account',
                        prefixIcon: const Icon(Icons.person_outline),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter the account name'
                            : null,
                      ),
                      const SizedBox(height: 32),
                      AppButton(
                        label: 'Save bank details',
                        isLoading: _saving,
                        onPressed: _save,
                      ),
                    ],
                  ),
                ),
    );
  }
}
