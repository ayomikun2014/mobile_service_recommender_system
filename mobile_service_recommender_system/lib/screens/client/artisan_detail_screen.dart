import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_service_recommender_system/models/artisan_model.dart';
import 'package:mobile_service_recommender_system/models/portfolio_model.dart';
import 'package:mobile_service_recommender_system/models/review_model.dart';
import 'package:mobile_service_recommender_system/providers/artisan_provider.dart';
import 'package:mobile_service_recommender_system/providers/auth_provider.dart';
import 'package:mobile_service_recommender_system/providers/core_providers.dart';
import 'package:mobile_service_recommender_system/providers/ui_providers.dart';
import 'package:mobile_service_recommender_system/routes/app_routes.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/app_button.dart';
import 'package:mobile_service_recommender_system/widgets/image_gallery.dart';
import 'package:mobile_service_recommender_system/widgets/profile_avatar.dart';
import 'package:mobile_service_recommender_system/widgets/rating_stars.dart';
import 'package:mobile_service_recommender_system/utils/formatters.dart';
import 'package:mobile_service_recommender_system/utils/error_messages.dart';

class ArtisanDetailScreen extends ConsumerWidget {
  const ArtisanDetailScreen({super.key, required this.artisanId});

  final String artisanId;

  /// Opens (or creates) the shared conversation with this artisan. The thread
  /// id is the two user ids sorted and joined with `_`, which is the same rule
  /// the companion ArtisanHub app uses — so both apps land in the same thread.
  Future<void> _openChat(
    BuildContext context,
    WidgetRef ref,
    ArtisanModel artisan,
  ) async {
    final myId = ref.read(authStateProvider).valueOrNull?.uid ?? '';
    if (myId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to send a message.')),
      );
      return;
    }

    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      final thread = await ref
          .read(chatRepositoryProvider)
          .getOrCreateChat(userIdA: myId, userIdB: artisan.id);
      router.push(AppRoutes.chatThreadPath(thread.id), extra: artisan.name);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(AppError.message(e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artisan = ref.watch(artisanByIdProvider(artisanId));
    if (artisan == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Artisan not found')),
      );
    }

    final services = artisan.services.isNotEmpty
        ? artisan.services
        : [
            ServiceItem(
              id: 's1',
              name: '${artisan.categoryName} — Standard visit',
              categoryId: artisan.categoryId,
              categoryName: artisan.categoryName,
              price: artisan.startingPrice,
            ),
          ];
    // Real reviews and portfolio items from the shared tables, so what an
    // artisan posts in either app shows up here.
    final reviews =
        ref.watch(artisanReviewsProvider(artisanId)).valueOrNull ??
        const <ReviewModel>[];
    final portfolioItems =
        ref.watch(artisanPortfolioProvider(artisanId)).valueOrNull ??
        const <PortfolioModel>[];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            actions: [
              IconButton(
                tooltip: 'Message',
                icon: const Icon(Icons.chat_bubble_outline),
                onPressed: () => _openChat(context, ref, artisan),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(artisan.name),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.primaryContainer,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: ProfileAvatar(
                    name: artisan.name,
                    imageUrl: artisan.photoUrl,
                    size: 96,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          artisan.categoryName,
                          style: AppTextStyles.titleMedium(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                      if (artisan.isVerified)
                        const Chip(
                          avatar: Icon(Icons.verified, size: 16),
                          label: Text('Verified'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      RatingStars(rating: artisan.rating, showValue: true),
                      const SizedBox(width: 8),
                      Text('(${artisan.reviewCount} reviews)'),
                    ],
                  ),
                  if (artisan.bio != null) ...[
                    const SizedBox(height: 16),
                    Text(artisan.bio!, style: AppTextStyles.bodyMedium()),
                  ],
                  const SizedBox(height: 24),
                  Text('Services', style: AppTextStyles.titleLarge()),
                  const SizedBox(height: 8),
                  ...services.map(
                    (s) => Card(
                      child: ListTile(
                        title: Text(s.name),
                        subtitle: Text(
                          s.description.isEmpty
                              ? '${s.durationMinutes} min'
                              : s.description,
                        ),
                        trailing: Text(Formatters.currency(s.price)),
                      ),
                    ),
                  ),
                  // Portfolio, shared with the companion app. Each item is
                  // one tile even when it holds several photos: tapping it
                  // opens the row of thumbnails, and from there each photo
                  // opens full screen one by one.
                  if (portfolioItems.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text('Portfolio', style: AppTextStyles.titleLarge()),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 128,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: portfolioItems.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (_, i) => _PortfolioPreview(
                          item: portfolioItems[i],
                          artisanName: artisan.name,
                        ),
                      ),
                    ),
                  ] else if (artisan.galleryImages.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Portfolio', style: AppTextStyles.titleLarge()),
                        TextButton.icon(
                          icon: const Icon(Icons.collections_rounded, size: 18),
                          label: Text(
                            'View all (${artisan.galleryImages.length})',
                          ),
                          onPressed: () => ImageGalleryDialog.open(
                            context,
                            urls: artisan.galleryImages,
                            title: '${artisan.name} — Portfolio',
                            subtitle: artisan.categoryName,
                            heroPrefix: 'artisan-portfolio',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () => ImageGalleryDialog.open(
                        context,
                        urls: artisan.galleryImages,
                        title: '${artisan.name} — Portfolio',
                        subtitle: artisan.categoryName,
                        heroPrefix: 'artisan-portfolio',
                      ),
                      child: AbsorbPointer(
                        child: ImageThumbRow(
                          urls: artisan.galleryImages,
                          size: 100,
                          heroPrefix: 'artisan-portfolio-strip',
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text('Location', style: AppTextStyles.titleLarge()),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => context.push(
                      '${AppRoutes.map}?lat=${artisan.latitude}&lng=${artisan.longitude}',
                    ),
                    child: Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.map_outlined),
                            SizedBox(width: 8),
                            Text('View on map'),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Reviews', style: AppTextStyles.titleLarge()),
                  const SizedBox(height: 8),
                  if (reviews.isEmpty)
                    Text(
                      'No reviews yet.',
                      style: AppTextStyles.bodyMedium(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                  ...reviews.map(
                    (r) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(r.clientName),
                      subtitle: Text(r.comment),
                      leading: RatingStars(
                        rating: r.rating.toDouble(),
                        size: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton(
            label: 'Book now',
            onPressed: () => context.push(
              '${AppRoutes.createBooking}?artisanId=${artisan.id}',
            ),
          ),
        ),
      ),
    );
  }
}

/// One portfolio item as a single 100x100 tile. Several photos collapse into
/// this one tile with a count badge; tapping it opens them as a row to pick
/// from, and from there they open full screen one by one.
class _PortfolioPreview extends StatelessWidget {
  const _PortfolioPreview({required this.item, required this.artisanName});

  final PortfolioModel item;
  final String artisanName;

  @override
  Widget build(BuildContext context) {
    final images = item.allImages;
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => ImageGalleryDialog.open(
              context,
              urls: images,
              title: item.title.isEmpty
                  ? '$artisanName — Portfolio'
                  : item.title,
              subtitle: item.description.isEmpty ? null : item.description,
              heroPrefix: 'portfolio-${item.id}',
            ),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: images.isEmpty
                      ? Container(
                          width: 100,
                          height: 100,
                          color: scheme.surfaceContainerHighest,
                        )
                      : Image.network(
                          images.first,
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 100,
                            height: 100,
                            color: scheme.surfaceContainerHighest,
                            child: const Icon(Icons.broken_image_outlined),
                          ),
                        ),
                ),
                if (item.hasMultipleImages)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.collections,
                            size: 11,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${images.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall(color: scheme.outline),
          ),
        ],
      ),
    );
  }
}
