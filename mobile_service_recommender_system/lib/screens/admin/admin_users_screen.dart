import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_service_recommender_system/constants/app_constants.dart';
import 'package:mobile_service_recommender_system/models/artisan_model.dart';
import 'package:mobile_service_recommender_system/models/user_model.dart';
import 'package:mobile_service_recommender_system/providers/admin_provider.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';
import 'package:mobile_service_recommender_system/widgets/empty_state.dart';
import 'package:mobile_service_recommender_system/widgets/error_view.dart';

/// Which side of the platform the list is showing.
enum _Audience { users, artisans }

/// Every account on the platform, split into users and artisans.
///
/// This screen used to render three hardcoded names (Kwame Mensah / Ama Osei /
/// Jane Client) whose Approve and Suspend buttons were `onPressed: () {}` —
/// nothing here reached the backend. It now lists the real `users` table and
/// the buttons call [ArtisanRepository.approve] / `.suspend` for real.
///
/// The rows are laid out from primitives rather than `Card` + `ListTile`: an
/// earlier version using those built correctly (verified — the item builder
/// ran with real names, under normal constraints, with no exception) but
/// painted nothing at all on the Android emulator.
class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  _Audience _audience = _Audience.users;

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(allUsersProvider);
    final artisansAsync = ref.watch(allArtisansProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: SegmentedButton<_Audience>(
              segments: const [
                ButtonSegment(value: _Audience.users, label: Text('Users')),
                ButtonSegment(
                  value: _Audience.artisans,
                  label: Text('Artisans'),
                ),
              ],
              selected: {_audience},
              onSelectionChanged: (s) =>
                  setState(() => _audience = s.first),
            ),
          ),
          Expanded(
            child: usersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorView.from(
                e,
                onRetry: () => ref.invalidate(allUsersProvider),
              ),
              data: (users) => _list(users, artisansAsync),
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(
    List<UserModel> users,
    AsyncValue<List<ArtisanModel>> artisansAsync,
  ) {
    // Approval status lives on the artisan record, not the user row.
    final statusById = <String, String>{
      for (final a in artisansAsync.valueOrNull ?? const <ArtisanModel>[])
        a.id: a.status,
    };

    // Administrators run this screen; they are not accounts to police from it.
    final visible = users
        .where((u) => u.role != AppConstants.roleAdmin)
        .where(
          (u) => _audience == _Audience.artisans
              ? u.role == AppConstants.roleArtisan
              : u.role != AppConstants.roleArtisan,
        )
        .toList()
      ..sort(
        (a, b) =>
            a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
      );

    if (visible.isEmpty) {
      return EmptyState(
        title: _audience == _Audience.artisans
            ? 'No artisans yet'
            : 'No users yet',
        message: _audience == _Audience.artisans
            ? 'Artisans appear here once they sign up.'
            : 'Clients appear here once they sign up.',
        icon: Icons.people_outline,
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(allUsersProvider);
        ref.invalidate(allArtisansProvider);
      },
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: 8),
        itemCount: visible.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) => _UserRow(
          user: visible[i],
          status: statusById[visible[i].uid],
        ),
      ),
    );
  }
}

class _UserRow extends ConsumerStatefulWidget {
  const _UserRow({required this.user, this.status});

  final UserModel user;

  /// Artisan approval status, or null for non-artisans.
  final String? status;

  @override
  ConsumerState<_UserRow> createState() => _UserRowState();
}

class _UserRowState extends ConsumerState<_UserRow> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, String done) async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      ref.invalidate(allArtisansProvider);
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(done)));
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(AppError.message(e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final status = widget.status;
    final scheme = Theme.of(context).colorScheme;
    final isArtisan = user.role == AppConstants.roleArtisan;
    final artisans = ref.read(artisanRepositoryProvider);

    final name = user.fullName.trim().isEmpty
        ? 'Unnamed account'
        : user.fullName.trim();
    final detail = [
      if (status != null) status,
      if (user.email.isNotEmpty) user.email,
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(name, style: AppTextStyles.titleSmall()),
                if (detail.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: AppTextStyles.caption(color: scheme.outline),
                  ),
                ],
              ],
            ),
          ),
          if (isArtisan) ...[
            const SizedBox(width: 12),
            if (_busy)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else ...[
              if (status != AppConstants.artisanStatusSuspended)
                TextButton(
                  onPressed: () => _run(
                    () => artisans.suspend(user.uid),
                    '$name suspended.',
                  ),
                  child: const Text('Suspend'),
                ),
              if (status != AppConstants.artisanStatusApproved)
                TextButton(
                  onPressed: () => _run(
                    () => artisans.approve(user.uid),
                    '$name approved.',
                  ),
                  child: const Text('Approve'),
                ),
            ],
          ],
        ],
      ),
    );
  }
}
