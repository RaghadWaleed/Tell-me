import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../localization/app_strings.dart';
import '../localization/locale_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../../features/providers/trip_state_provider.dart';

class AnnouncementCenterSheet extends ConsumerWidget {
  const AnnouncementCenterSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AnnouncementCenterSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = ref.watch(isArabicProvider);
    final trip = ref.watch(tripStateProvider);
    final announcements = trip.announcements;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      decoration: const BoxDecoration(
        color: AppColors.warmIvory,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.borderStone,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.peachTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        LucideIcons.bellRing,
                        size: 20,
                        color: AppColors.fieryCoral,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      AppStrings.get('notificationsTitle', isArabic: isArabic),
                      style: AppTypography.getDisplayFont(
                        isArabic,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(LucideIcons.x, color: AppColors.charcoalMuted),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.borderStone, height: 24),

          // List of announcements
          Flexible(
            child: announcements.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(LucideIcons.bellOff,
                            size: 44, color: AppColors.charcoalSubtle),
                        const SizedBox(height: 12),
                        Text(
                          AppStrings.get('noNotifications', isArabic: isArabic),
                          textAlign: TextAlign.center,
                          style: AppTypography.getBodyFont(
                            isArabic,
                            fontSize: 14,
                            color: AppColors.charcoalMuted,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    shrinkWrap: true,
                    itemCount: announcements.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = announcements[index];
                      final isUrgent = item.isUrgent;

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isUrgent
                              ? AppColors.roseTint
                              : AppColors.surfaceWhite,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isUrgent
                                ? AppColors.roseBorder
                                : AppColors.borderStone,
                            width: 1.2,
                          ),
                          boxShadow: AppColors.cardShadow,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isUrgent
                                    ? AppColors.crimsonAlert
                                    : AppColors.fieryCoral,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isUrgent
                                    ? LucideIcons.alertCircle
                                    : LucideIcons.volume2,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          item.getTitle(isArabic),
                                          style: AppTypography.getBodyFont(
                                            isArabic,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: isUrgent
                                                ? AppColors.crimsonAlert
                                                : AppColors.deepCharcoal,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _formatTimeAgo(item.timestamp, isArabic),
                                        style: AppTypography.getBodyFont(
                                          isArabic,
                                          fontSize: 11,
                                          color: AppColors.charcoalMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.getMessage(isArabic),
                                    style: AppTypography.getBodyFont(
                                      isArabic,
                                      fontSize: 13,
                                      color: isUrgent
                                          ? AppColors.deepCharcoal
                                          : AppColors.charcoalMuted,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  String _formatTimeAgo(DateTime dt, bool isArabic) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) {
      return AppStrings.get('justNow', isArabic: isArabic);
    }
    return AppStrings.get('minsAgo',
        isArabic: isArabic, params: {'mins': diff.inMinutes.toString()});
  }
}
