import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Bottom-navigation icon that carries a live count badge.
///
/// The count stays visible while it is greater than zero, so a tab shows
/// activity (unread chats, bookings needing attention) without the user
/// having to open it. Passing 0 renders a plain icon.
class TabIcon extends StatelessWidget {
  const TabIcon({
    super.key,
    required this.icon,
    required this.count,
    this.color = AppColors.error,
  });

  final IconData icon;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return Icon(icon);

    return Badge(
      backgroundColor: color,
      textColor: Colors.white,
      // Keep very large counts from stretching the tab.
      label: Text(count > 99 ? '99+' : '$count'),
      child: Icon(icon),
    );
  }
}
