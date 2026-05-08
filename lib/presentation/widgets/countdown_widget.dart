import 'package:flutter/material.dart';

/// Countdown widget displaying time until event — theme aware.
class CountdownWidget extends StatelessWidget {
  final String countdownText;
  final Color statusColor;

  const CountdownWidget({
    super.key,
    required this.countdownText,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: statusColor.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_outlined, color: statusColor, size: 18),
          const SizedBox(width: 8),
          Text(
            countdownText,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: statusColor,
            ),
          ),
        ],
      ),
    );
  }
}
