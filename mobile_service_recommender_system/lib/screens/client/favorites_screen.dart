import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/favorite_provider.dart';
import 'package:mobile_service_recommender_system/providers/ui_providers.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/widgets/artisan_card.dart';
import 'package:mobile_service_recommender_system/widgets/empty_state.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Real favourites from the shared table — this used to just show the
    // first two artisans regardless of what the user had saved.
    final me = ref.watch(authStateProvider).valueOrNull;
    final savedIds = me == null
        ? const <String>[]
        : (ref.watch(favoriteArtisanIdsProvider(me.uid)).valueOrNull ??
              const <String>[]);
    final favorites = ref
        .watch(artisansListProvider)
        .where((a) => savedIds.contains(a.userId))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: favorites.isEmpty
          ? const EmptyState(
              title: 'No favorites yet',
              message: 'Save artisans you like for quick access.',
              icon: Icons.favorite_border,
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ArtisanCard(
                  artisan: favorites[i],
                  width: double.infinity,
                  onTap: () => context.push(
                    AppRoutes.artisanDetailPath(favorites[i].id),
                  ),
                ),
              ),
            ),
    );
  }
}
