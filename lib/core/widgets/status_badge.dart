import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    required this.icon,
  });

  factory StatusBadge.fromStage(String stage) {
    switch (stage) {
      case 'مقبول للتوظيف':
        return StatusBadge(label: stage, color: AppTheme.careerTeal, icon: Icons.check_circle_rounded);
      case 'مقابلة شخصية':
        return StatusBadge(label: stage, color: AppTheme.interviewCoral, icon: Icons.event_available_rounded);
      case 'معتذر':
        return StatusBadge(label: stage, color: AppTheme.dangerCrimson, icon: Icons.cancel_rounded);
      default:
        return StatusBadge(label: stage, color: AppTheme.warmAmber, icon: Icons.hourglass_top_rounded);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
