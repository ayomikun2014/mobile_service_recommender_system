import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/category_model.dart';
import 'core_providers.dart';

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final repo = ref.watch(categoryRepositoryProvider);
  await repo.seedDefaultsIfEmpty();
  return repo.listActive();
});

/// All categories, active or not — used by the admin management screen.
final allCategoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  return ref.watch(categoryRepositoryProvider).listAll();
});
