import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_service_recommender_system/models/booking_model.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/status_chip.dart';
import 'package:mobile_service_recommender_system/utils/formatters.dart';

class BookingCard extends StatelessWidget {
  const BookingCard({
    super.key,
    required this.booking,
    this.onTap,
  });

  final BookingModel booking;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final date = booking.scheduledAt;
    final dateStr = DateFormat.yMMMd().add_jm().format(date);
    final serviceLabel =
        booking.serviceName.isEmpty ? 'Service' : booking.serviceName;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      serviceLabel,
                      style: AppTextStyles.titleMedium(),
                    ),
                  ),
                  StatusChip(status: booking.status),
                ],
              ),
              const SizedBox(height: 8),
              if (booking.artisanName.isNotEmpty)
                Text(
                  booking.artisanName,
                  style: AppTextStyles.bodyMedium(),
                ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.schedule, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(dateStr, style: AppTextStyles.bodySmall()),
                  ),
                  Text(
                    Formatters.currency(booking.amountDue),
                    style: AppTextStyles.titleSmall(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
