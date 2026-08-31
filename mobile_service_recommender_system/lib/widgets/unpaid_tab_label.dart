import 'package:flutter/material.dart';

/// Tab label for outstanding payments, with a count badge when any are due.
///
/// Shared by the client's Bookings tabs and the artisan's Jobs tabs so the
/// same balance reads identically on both sides.
class UnpaidTabLabel extends StatelessWidget {
  const UnpaidTabLabel({super.key, required this.count, this.label = 'Unpaid'});

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return Text(label);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label),
        const SizedBox(width: 8),
        Badge(label: Text('$count')),
      ],
    );
  }
}
