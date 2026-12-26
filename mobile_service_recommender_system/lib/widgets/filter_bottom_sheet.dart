import 'package:flutter/material.dart';
import 'package:mobile_service_recommender_system/models/category_model.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';
import 'package:mobile_service_recommender_system/widgets/app_button.dart';
import 'package:mobile_service_recommender_system/widgets/category_chip.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({
    super.key,
    required this.categories,
    this.initialCategoryId,
    this.initialMaxDistance,
    this.initialMinRating,
    this.onApply,
  });

  final List<CategoryModel> categories;
  final String? initialCategoryId;
  final double? initialMaxDistance;
  final double? initialMinRating;
  final void Function({
    String? categoryId,
    double? maxDistanceKm,
    double? minRating,
    bool verifiedOnly,
  })?
  onApply;

  static Future<void> show(
    BuildContext context, {
    required List<CategoryModel> categories,
    String? initialCategoryId,
    double? initialMaxDistance,
    double? initialMinRating,
    void Function({
      String? categoryId,
      double? maxDistanceKm,
      double? minRating,
      bool verifiedOnly,
    })?
    onApply,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => FilterBottomSheet(
        categories: categories,
        initialCategoryId: initialCategoryId,
        initialMaxDistance: initialMaxDistance,
        initialMinRating: initialMinRating,
        onApply: onApply,
      ),
    );
  }

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late String? _categoryId;
  late double _maxDistance;
  late double _minRating;
  bool _verifiedOnly = false;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.initialCategoryId;
    _maxDistance = widget.initialMaxDistance ?? 25;
    _minRating = widget.initialMinRating ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
          top: 8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filters', style: AppTextStyles.headlineSmall()),
            const SizedBox(height: 16),
            Text('Category', style: AppTextStyles.titleSmall()),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                CategoryChip(
                  label: 'All',
                  selected: _categoryId == null,
                  onTap: () => setState(() => _categoryId = null),
                ),
                ...widget.categories.map(
                  (c) => CategoryChip(
                    label: c.name,
                    selected: _categoryId == c.id,
                    onTap: () => setState(() => _categoryId = c.id),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Max distance: ${_maxDistance.round()} km',
              style: AppTextStyles.titleSmall(),
            ),
            Slider(
              value: _maxDistance,
              min: 1,
              max: 50,
              divisions: 49,
              label: '${_maxDistance.round()} km',
              onChanged: (v) => setState(() => _maxDistance = v),
            ),
            Text(
              'Minimum rating: ${_minRating.toStringAsFixed(1)}',
              style: AppTextStyles.titleSmall(),
            ),
            Slider(
              value: _minRating,
              min: 0,
              max: 5,
              divisions: 10,
              label: _minRating.toStringAsFixed(1),
              onChanged: (v) => setState(() => _minRating = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Verified artisans only'),
              value: _verifiedOnly,
              onChanged: (v) => setState(() => _verifiedOnly = v),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Apply filters',
              onPressed: () {
                widget.onApply?.call(
                  categoryId: _categoryId,
                  maxDistanceKm: _maxDistance,
                  minRating: _minRating,
                  verifiedOnly: _verifiedOnly,
                );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
