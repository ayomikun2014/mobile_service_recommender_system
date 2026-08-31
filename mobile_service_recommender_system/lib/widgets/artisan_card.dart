import 'package:flutter/material.dart';
import 'package:mobile_service_recommender_system/models/artisan_model.dart';
import 'package:mobile_service_recommender_system/theme/app_colors.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/profile_avatar.dart';
import 'package:mobile_service_recommender_system/widgets/rating_stars.dart';

class ArtisanCard extends StatelessWidget {
  const ArtisanCard({
    super.key,
    required this.artisan,
    this.onTap,
    this.width,
  });

  final ArtisanModel artisan;
  final VoidCallback? onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final distance = artisan.distanceKm;

    return SizedBox(
      width: width ?? 220,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProfileAvatar(
                      name: artisan.name,
                      imageUrl: artisan.photoUrl,
                      size: 42,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  artisan.name,
                                  style: AppTextStyles.titleMedium(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (artisan.isVerified)
                                const Padding(
                                  padding: EdgeInsets.only(left: 4),
                                  child: Icon(
                                    Icons.verified,
                                    size: 18,
                                    color: AppColors.primaryTeal,
                                  ),
                                ),
                            ],
                          ),
                          Text(
                            artisan.categoryName,
                            style: AppTextStyles.bodySmall(
                              color: AppColors.mediumGray,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    RatingStars(rating: artisan.rating, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      artisan.rating.toStringAsFixed(1),
                      style: AppTextStyles.labelMedium(),
                    ),
                    Text(
                      ' (${artisan.reviewCount})',
                      style: AppTextStyles.caption(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (distance != null)
                      Row(
                        children: [
                          Icon(
                            Icons.near_me_outlined,
                            size: 16,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${distance.toStringAsFixed(1)} km',
                            style: AppTextStyles.bodySmall(),
                          ),
                        ],
                      )
                    else
                      const SizedBox.shrink(),
                    // Naira, grouped — this read "From $1500" before.
                    Flexible(
                      child: Text(
                        artisan.priceRangeLabel,
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleSmall(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
