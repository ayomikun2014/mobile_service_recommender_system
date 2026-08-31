import 'package:flutter/material.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/app_button.dart';

class AdminComplaintsScreen extends StatelessWidget {
  const AdminComplaintsScreen({super.key});

  static const _complaints = [
    ('Late arrival', 'Client reported artisan was 2h late', 'open'),
    ('Payment dispute', 'Refund requested for job #1042', 'review'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Complaints')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _complaints.length,
        itemBuilder: (_, i) {
          final c = _complaints[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(c.$1, style: AppTextStyles.titleMedium()),
                      ),
                      Chip(label: Text(c.$3)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(c.$2),
                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Resolve',
                    expand: false,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
