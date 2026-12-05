import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../models/trip_model.dart';
import 'circular_countdown_timer.dart';

class PassengerHeroCard extends StatelessWidget {
  final TripModel trip;
  final bool isArabic;

  const PassengerHeroCard({
    super.key,
    required this.trip,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.98, end: 1.0).animate(animation),
            child: child,
          ),
        );
      },
      child: _buildCurrentStateCard(context),
    );
  }

  Widget _buildCurrentStateCard(BuildContext context) {
    switch (trip.status) {
      case TripStatus.cruising:
      case TripStatus.departed:
        return _buildCruisingCard(context);
      case TripStatus.restStopActive:
        if (trip.isTimerUrgent) {
          return _buildUrgentCard(context);
        }
        return _buildRestStopCard(context);
      case TripStatus.urgentBoarding:
        return _buildUrgentCard(context);
    }
  }

  /// 1. Cruising Card: Calm Ivory / Charcoal
  Widget _buildCruisingCard(BuildContext context) {
    return Container(
      key: const ValueKey('cruising_card'),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderStone, width: 1.2),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.warmIvoryDarker,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(LucideIcons.compass, color: AppColors.deepCharcoal, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.get('cruisingTitle', isArabic: isArabic),
                      style: AppTypography.getDisplayFont(
                        isArabic,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepCharcoal,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isArabic ? trip.routeAr : trip.routeEn,
                      style: AppTypography.getBodyFont(
                        isArabic,
                        fontSize: 13,
                        color: AppColors.charcoalMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.mintTint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.mintBorder),
                ),
                child: Text(
                  isArabic ? 'على المسار' : 'En Route',
                  style: AppTypography.getBodyFont(
                    isArabic,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.sageEmerald,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.warmIvory,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderStone),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(LucideIcons.coffee, size: 18, color: AppColors.fieryCoral),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppStrings.get(
                          'cruisingSubtitle',
                          isArabic: isArabic,
                          params: {
                            'stop': isArabic
                                ? trip.currentStopNameAr
                                : trip.currentStopNameEn,
                          },
                        ),
                        style: AppTypography.getBodyFont(
                          isArabic,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(LucideIcons.clock, size: 18, color: AppColors.charcoalMuted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppStrings.get(
                          'cruisingEta',
                          isArabic: isArabic,
                          params: {'eta': trip.nextEta},
                        ),
                        style: AppTypography.getBodyFont(
                          isArabic,
                          fontSize: 13,
                          color: AppColors.charcoalMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 2. Rest Stop Card: Fiery Coral with Circular Ring & Driver Instructions
  Widget _buildRestStopCard(BuildContext context) {
    final endTime = trip.breakEndTime;
    final formattedEndTime = endTime != null
        ? '${endTime.hour}:${endTime.minute.toString().padLeft(2, '0')}'
        : '4:30 PM';

    return Container(
      key: const ValueKey('rest_stop_card'),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.peachBorder, width: 1.4),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        children: [
          // Station Name & Rest Badge
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.peachTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(LucideIcons.coffee, color: AppColors.fieryCoral, size: 18),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isArabic ? trip.currentStopNameAr : trip.currentStopNameEn,
                        style: AppTypography.getDisplayFont(
                          isArabic,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.peachTint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.peachBorder),
                ),
                child: Text(
                  isArabic ? 'استراحة' : 'Rest Stop',
                  style: AppTypography.getBodyFont(
                    isArabic,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.fieryCoral,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Circular Animated Countdown Timer
          CircularCountdownTimer(
            remaining: trip.remainingDuration,
            totalMinutes: trip.breakDurationMinutes,
            isUrgent: false,
            isArabic: isArabic,
          ),
          const SizedBox(height: 20),

          // Driver Instruction Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.peachTint,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.peachBorder, width: 1.2),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.info, size: 20, color: AppColors.fieryCoral),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppStrings.get(
                      'breakActiveSubtitle',
                      isArabic: isArabic,
                      params: {'time': formattedEndTime},
                    ),
                    style: AppTypography.getBodyFont(
                      isArabic,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepCharcoal,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 3. Urgent Boarding Card: Pulsing alert with Crimson Alert banner
  Widget _buildUrgentCard(BuildContext context) {
    return Container(
      key: const ValueKey('urgent_boarding_card'),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.roseTint,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.roseBorder, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: AppColors.crimsonAlert.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Urgent Alert Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.crimsonAlert,
                  shape: BoxShape.circle,
                ),
                child: const Icon(LucideIcons.alertTriangle, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  AppStrings.get('urgentPassengerTitle', isArabic: isArabic),
                  style: AppTypography.getDisplayFont(
                    isArabic,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.crimsonAlert,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Countdown Ring in Red
          CircularCountdownTimer(
            remaining: trip.remainingDuration,
            totalMinutes: trip.breakDurationMinutes,
            isUrgent: true,
            isArabic: isArabic,
          ),
          const SizedBox(height: 18),

          // Urgent Instruction Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.roseBorder, width: 1.2),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.bus, size: 22, color: AppColors.crimsonAlert),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppStrings.get('urgentPassengerSubtitle', isArabic: isArabic),
                    style: AppTypography.getBodyFont(
                      isArabic,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepCharcoal,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
