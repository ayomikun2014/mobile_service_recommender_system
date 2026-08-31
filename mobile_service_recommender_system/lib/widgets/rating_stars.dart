import 'package:flutter/material.dart';
import 'package:mobile_service_recommender_system/theme/app_colors.dart';

class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 18,
    this.maxStars = 5,
    this.showValue = false,
  });

  final double rating;
  final double size;
  final int maxStars;
  final bool showValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(maxStars, (index) {
          final starValue = index + 1;
          IconData icon;
          if (rating >= starValue) {
            icon = Icons.star_rounded;
          } else if (rating >= starValue - 0.5) {
            icon = Icons.star_half_rounded;
          } else {
            icon = Icons.star_outline_rounded;
          }
          return Icon(
            icon,
            size: size,
            color: AppColors.accentAmber,
          );
        }),
        if (showValue) ...[
          const SizedBox(width: 4),
          Text(rating.toStringAsFixed(1)),
        ],
      ],
    );
  }
}
