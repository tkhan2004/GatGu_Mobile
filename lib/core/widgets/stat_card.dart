import 'package:flutter/material.dart';

/// Modern stat card widget with icon and value
class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? iconColor;
  final bool isDark;

  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.backgroundColor,
    this.textColor,
    this.iconColor,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? (isDark ? Colors.black : Colors.white);
    final txtColor = textColor ?? (isDark ? Colors.white : Colors.black);
    final icnColor = iconColor ?? (isDark ? Colors.white : Colors.black);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: icnColor.withOpacity(0.7),
            size: 28,
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: txtColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: txtColor.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}
