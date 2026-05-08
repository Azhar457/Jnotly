import 'package:flutter/material.dart';

/// Status badge widget — theme aware.
class StatusBadgeWidget extends StatelessWidget {
  final String statusName;
  final Color statusColor;

  const StatusBadgeWidget({
    super.key,
    required this.statusName,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: statusColor.withAlpha(30),
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Text(
        statusName,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: statusColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
