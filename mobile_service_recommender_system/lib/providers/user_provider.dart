import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import 'auth_provider.dart';
import 'core_providers.dart';

final currentUserProfileProvider = FutureProvider.family<UserModel?, String>(
  (ref, userId) async {
    if (userId.isEmpty) return null;
    return ref.watch(userRepositoryProvider).getById(userId);
  },
);

final userProfileStreamProvider = StreamProvider.family<UserModel?, String>(
  (ref, userId) {
    return ref.watch(userRepositoryProvider).watchById(userId);
  },
);

final authUserProfileProvider = Provider<AsyncValue<UserModel?>>((ref) {
  final auth = ref.watch(authStateProvider);
  return auth.when(
    data: (user) {
      if (user == null) return const AsyncValue.data(null);
      return ref.watch(userProfileStreamProvider(user.uid));
    },
    loading: () => const AsyncValue.loading(),
    error: AsyncValue.error,
  );
});
