import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

/// Rounded status pill badge for tables, cards, and notifications.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    required this.backgroundColor,
    this.icon,
  });

  factory StatusBadge.fromStatus(String status) {
    final normalized = status.trim().toLowerCase();
    if (normalized == 'active' ||
        normalized == 'verified' ||
        normalized == 'approved' ||
        normalized == 'good') {
      return StatusBadge(
        label: status,
        color: AppColors.success,
        backgroundColor: AppColors.successBg,
      );
    }
    if (normalized == 'pending' ||
        normalized == 'on leave' ||
        normalized.contains('low')) {
      return StatusBadge(
        label: status,
        color: AppColors.warning,
        backgroundColor: AppColors.warningBg,
      );
    }
    if (normalized == 'rejected' ||
        normalized == 'critical' ||
        normalized == 'at risk' ||
        normalized == 'suspended') {
      return StatusBadge(
        label: status,
        color: AppColors.danger,
        backgroundColor: AppColors.dangerBg,
      );
    }
    return StatusBadge(
      label: status,
      color: AppColors.primary,
      backgroundColor: AppColors.primaryLight,
    );
  }

  final String label;
  final Color color;
  final Color backgroundColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
