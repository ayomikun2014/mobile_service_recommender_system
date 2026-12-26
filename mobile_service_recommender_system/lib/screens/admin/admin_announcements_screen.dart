import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/widgets/app_button.dart';
import 'package:mobile_service_recommender_system/widgets/app_text_field.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';

/// Publishes to the shared `announcements` table, and drops a notification on
/// every account so it shows up in the notifications tab of both apps.
class AdminAnnouncementsScreen extends ConsumerStatefulWidget {
  const AdminAnnouncementsScreen({super.key});

  @override
  ConsumerState<AdminAnnouncementsScreen> createState() =>
      _AdminAnnouncementsScreenState();
}

class _AdminAnnouncementsScreenState
    extends ConsumerState<AdminAnnouncementsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _publish() async {
    if (!_formKey.currentState!.validate()) {
      _snack('Please check the highlighted fields and try again.');
      return;
    }

    final me = ref.read(authStateProvider).valueOrNull;
    if (me == null) {
      _snack('Please sign in again.');
      return;
    }

    setState(() => _loading = true);
    try {
      await ref
          .read(adminRepositoryProvider)
          .publishAnnouncement(
            title: _title.text.trim(),
            body: _body.text.trim(),
            adminId: me.uid,
          );

      if (!mounted) return;
      Navigator.pop(context);
      _snack('Announcement published');
    } catch (e) {
      if (mounted) {
        _snack(
          'Could not publish: '
          '${AppError.message(e)}',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New announcement')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              AppTextField(
                controller: _title,
                label: 'Title',
                validator: (v) => requiredValidator(v, field: 'Title'),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _body,
                label: 'Message',
                maxLines: 5,
                validator: (v) => requiredValidator(v, field: 'Message'),
              ),
              const Spacer(),
              AppButton(
                label: 'Publish',
                isLoading: _loading,
                onPressed: _publish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
