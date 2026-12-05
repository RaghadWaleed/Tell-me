import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../localization/locale_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class LanguageTogglePill extends ConsumerWidget {
  final bool darkStyle;

  const LanguageTogglePill({
    super.key,
    this.darkStyle = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = ref.watch(isArabicProvider);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          ref.read(isArabicProvider.notifier).toggle();
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: darkStyle
                ? Colors.white.withValues(alpha: 0.12)
                : AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: darkStyle
                  ? Colors.white.withValues(alpha: 0.2)
                  : AppColors.borderStone,
              width: 1.2,
            ),
            boxShadow: darkStyle ? null : AppColors.cardShadow,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.globe,
                size: 14,
                color: darkStyle ? Colors.white : AppColors.deepCharcoal,
              ),
              const SizedBox(width: 6),
              Text(
                isArabic ? 'English' : 'عربي',
                style: AppTypography.getBodyFont(
                  isArabic,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: darkStyle ? Colors.white : AppColors.deepCharcoal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
