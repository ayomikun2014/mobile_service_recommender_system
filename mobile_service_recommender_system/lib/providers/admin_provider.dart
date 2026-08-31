import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/artisan_model.dart';
import '../models/user_model.dart';
import '../repositories/admin_repository.dart';
import 'core_providers.dart';

final adminStatsProvider = FutureProvider<AdminStats>((ref) async {
  return ref.watch(adminRepositoryProvider).fetchStats();
});

final openComplaintsProvider = FutureProvider((ref) async {
  return ref.watch(adminRepositoryProvider).listComplaints(status: 'open');
});

/// Every account on the platform, for the admin Users tab.
final allUsersProvider = FutureProvider<List<UserModel>>((ref) async {
  return ref.watch(adminRepositoryProvider).listUsers();
});

/// Every artisan record regardless of approval status, so the Users tab can
/// show pending sign-ups. The public `artisanListProvider` is approved-only.
final allArtisansProvider = FutureProvider<List<ArtisanModel>>((ref) async {
  return ref.watch(artisanRepositoryProvider).listAll();
});
