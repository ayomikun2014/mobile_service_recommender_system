import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/models/artisan_model.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/ui_providers.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/widgets/artisan_card.dart';
import 'package:mobile_service_recommender_system/widgets/empty_state.dart';
import 'package:mobile_service_recommender_system/widgets/filter_bottom_sheet.dart';
import 'package:mobile_service_recommender_system/widgets/search_bar_widget.dart';

class ClientSearchScreen extends ConsumerStatefulWidget {
  const ClientSearchScreen({super.key});

  @override
  ConsumerState<ClientSearchScreen> createState() => _ClientSearchScreenState();
}

class _ClientSearchScreenState extends ConsumerState<ClientSearchScreen> {
  final _query = TextEditingController();
  String? _categoryId;
  double _maxDistance = 25;
  double _minRating = 0;
  bool _verifiedOnly = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<ArtisanModel> _filterArtisans() {
    final artisans = ref.read(artisansProvider);
    final q = _query.text.trim().toLowerCase();
    return artisans.where((a) {
      if (q.isNotEmpty &&
          !a.name.toLowerCase().contains(q) &&
          !a.categoryName.toLowerCase().contains(q)) {
        return false;
      }
      if (_categoryId != null &&
          a.categoryId != _categoryId &&
          !a.categories.any(
            (c) => c.toLowerCase() == _categoryId!.toLowerCase(),
          )) {
        return false;
      }
      if (_verifiedOnly && !a.isVerified) return false;
      if (a.rating < _minRating) return false;
      if (a.distanceKm != null && a.distanceKm! > _maxDistance) return false;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(demoCategoriesListProvider);
    final results = _filterArtisans();

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SearchBarWidget(
              controller: _query,
              onChanged: (_) => setState(() {}),
              onFilterTap: () => FilterBottomSheet.show(
                context,
                categories: categories,
                initialCategoryId: _categoryId,
                initialMaxDistance: _maxDistance,
                initialMinRating: _minRating,
                onApply:
                    ({
                      categoryId,
                      maxDistanceKm,
                      minRating,
                      verifiedOnly = false,
                    }) {
                      setState(() {
                        _categoryId = categoryId;
                        _maxDistance = maxDistanceKm ?? 25;
                        _minRating = minRating ?? 0;
                        _verifiedOnly = verifiedOnly;
                      });
                    },
              ),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? const EmptyState(
                    title: 'No artisans found',
                    message: 'Try adjusting your search or filters.',
                    icon: Icons.search_off,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: results.length,
                    itemBuilder: (_, i) {
                      final artisan = results[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ArtisanCard(
                          artisan: artisan,
                          width: double.infinity,
                          onTap: () => context.push(
                            AppRoutes.artisanDetailPath(artisan.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
