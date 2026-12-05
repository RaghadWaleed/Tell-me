import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum BadgeType {
  boarded,
  missing,
  restStop,
  urgent,
}

class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeType type;
  final bool isArabic;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.type,
    required this.isArabic,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color border;
    Color text;

    switch (type) {
      case BadgeType.boarded:
        bg = AppColors.mintTint;
        border = AppColors.mintBorder;
        text = AppColors.sageEmerald;
        break;
      case BadgeType.missing:
        bg = AppColors.amberTint;
        border = const Color(0xFFFDE68A);
        text = AppColors.amberLate;
        break;
      case BadgeType.restStop:
        bg = AppColors.peachTint;
        border = AppColors.peachBorder;
        text = AppColors.fieryCoral;
        break;
      case BadgeType.urgent:
        bg = AppColors.roseTint;
        border = AppColors.roseBorder;
        text = AppColors.crimsonAlert;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: border, width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: text),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTypography.getBodyFont(
              isArabic,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: text,
            ),
          ),
        ],
      ),
    );
  }
}
