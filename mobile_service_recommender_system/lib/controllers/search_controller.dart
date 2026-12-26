import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/artisan_repository.dart';
import '../providers/artisan_provider.dart';
import '../providers/core_providers.dart';

export '../repositories/artisan_repository.dart' show ArtisanSearchFilters;

class ArtisanSearchController extends StateNotifier<ArtisanSearchFilters> {
  ArtisanSearchController(this._ref) : super(const ArtisanSearchFilters());

  final Ref _ref;

  void setQuery(String? query) {
    state = state.copyWith(query: query);
    if (query != null && query.trim().isNotEmpty) {
      _ref.read(localStorageServiceProvider).addRecentSearch(query);
    }
    _ref.invalidate(artisanSearchProvider(state));
  }

  void setCategory(String? categoryId) {
    state = state.copyWith(categoryId: categoryId);
    _ref.invalidate(artisanSearchProvider(state));
  }

  void setMinRating(double? rating) {
    state = state.copyWith(minRating: rating);
    _ref.invalidate(artisanSearchProvider(state));
  }

  void setMaxPrice(double? price) {
    state = state.copyWith(maxPrice: price);
    _ref.invalidate(artisanSearchProvider(state));
  }

  void setAvailableOnly(bool value) {
    state = state.copyWith(availableOnly: value);
    _ref.invalidate(artisanSearchProvider(state));
  }

  void reset() {
    state = const ArtisanSearchFilters();
    _ref.invalidate(artisanSearchProvider(state));
  }
}

final artisanSearchControllerProvider =
    StateNotifierProvider<ArtisanSearchController, ArtisanSearchFilters>((ref) {
      return ArtisanSearchController(ref);
    });

final recentSearchesProvider = FutureProvider<List<String>>((ref) async {
  final storage = ref.watch(localStorageServiceProvider);
  await storage.init();
  return storage.getRecentSearches();
});
