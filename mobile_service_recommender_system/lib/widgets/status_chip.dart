import 'package:flutter/material.dart';
import 'package:mobile_service_recommender_system/constants/app_constants.dart';
import 'package:mobile_service_recommender_system/theme/app_colors.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final String status;

  ({Color bg, Color fg, String label}) _style() {
    switch (status.toLowerCase()) {
      case 'pending':
        return (
          bg: AppColors.warningLight,
          fg: AppColors.warning,
          label: 'Pending',
        );
      case 'accepted':
        return (bg: AppColors.infoLight, fg: AppColors.info, label: 'Accepted');
      case 'inprogress':
      case 'in_progress':
        return (
          bg: AppColors.infoLight,
          fg: AppColors.info,
          label: 'In progress',
        );
      case 'completed':
        return (
          bg: AppColors.successLight,
          fg: AppColors.success,
          label: 'Completed',
        );
      case 'cancelled':
        return (
          bg: AppColors.errorLight,
          fg: AppColors.error,
          label: 'Cancelled',
        );
      case 'rejected':
        return (
          bg: AppColors.errorLight,
          fg: AppColors.error,
          label: 'Rejected',
        );
      default:
        if (AppConstants.bookingStatuses.contains(status)) {
          return (
            bg: AppColors.lightGray,
            fg: AppColors.darkGray,
            label: status,
          );
        }
        return (bg: AppColors.lightGray, fg: AppColors.darkGray, label: status);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _style();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: s.bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(s.label, style: AppTextStyles.labelSmall(color: s.fg)),
    );
  }
}
