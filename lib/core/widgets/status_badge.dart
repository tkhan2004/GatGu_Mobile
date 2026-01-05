import 'package:flutter/material.dart';
import 'package:drowsiness_detection_app/core/constants/app_colors.dart';
import 'package:drowsiness_detection_app/core/constants/app_strings.dart';

/// Status badge widget for displaying driver status
class StatusBadge extends StatelessWidget {
  final String status; // 'awake', 'distracted', 'drowsy'
  final double? confidence;
  final bool showConfidence;

  const StatusBadge({
    super.key,
    required this.status,
    this.confidence,
    this.showConfidence = true,
  });

  Color get _statusColor {
    switch (status.toLowerCase()) {
      case 'awake':
        return AppColors.statusAwake;
      case 'distracted':
        return AppColors.statusDistracted;
      case 'drowsy':
        return AppColors.statusDrowsy;
      default:
        return AppColors.textSecondary;
    }
  }

  String get _statusText {
    switch (status.toLowerCase()) {
      case 'awake':
        return AppStrings.statusAwake;
      case 'distracted':
        return AppStrings.statusDistracted;
      case 'drowsy':
        return AppStrings.statusDrowsy;
      default:
        return status;
    }
  }

  IconData get _statusIcon {
    switch (status.toLowerCase()) {
      case 'awake':
        return Icons.check_circle;
      case 'distracted':
        return Icons.warning;
      case 'drowsy':
        return Icons.error;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: _statusColor.withOpacity(0.1),
        border: Border.all(color: _statusColor, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _statusIcon,
                color: _statusColor,
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                _statusText,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _statusColor,
                ),
              ),
            ],
          ),
          if (showConfidence && confidence != null) ...[
            const SizedBox(height: 8),
            Text(
              '${AppStrings.confidence}: ${(confidence! * 100).toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: _statusColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
