import 'package:flutter/material.dart';
import 'package:mobile_service_recommender_system/theme/app_text_styles.dart';

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    this.selected = false,
    this.icon,
    this.onTap,
  });

  final String label;
  final bool selected;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilterChip(
      label: Text(label, style: AppTextStyles.labelMedium()),
      selected: selected,
      onSelected: onTap != null ? (_) => onTap!() : null,
      avatar: icon != null ? Icon(icon, size: 18) : null,
      selectedColor: scheme.primaryContainer,
      checkmarkColor: scheme.onPrimaryContainer,
      showCheckmark: selected,
    );
  }
}
