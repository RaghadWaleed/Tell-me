import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../models/trip_model.dart';
import '../../passenger/passenger_dashboard_screen.dart';

class DriverHeaderCard extends ConsumerWidget {
  final TripModel trip;
  final bool isArabic;

  const DriverHeaderCard({
    super.key,
    required this.trip,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boarded = trip.boardedCount;
    final total = trip.totalSeats;
    final ratio = trip.boardedRatio;
    final percent = (ratio * 100).toInt();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.deepCharcoal,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF383838), width: 1.2),
        boxShadow: AppColors.elevatedShadow,
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Bus ID + Role Switch Quick Pill (Responsive)
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.bus, size: 14, color: Colors.white70),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          trip.busId,
                          style: AppTypography.getBodyFont(
                            isArabic,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        flex: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.fieryCoral.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            trip.tripCode,
                            style: AppTypography.getBodyFont(
                              isArabic,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppColors.fieryCoralLight,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Quick Switch to Passenger View button
              InkWell(
                onTap: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const PassengerDashboardScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.peachTint.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.fieryCoral.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.user, size: 12, color: AppColors.fieryCoralLight),
                      const SizedBox(width: 4),
                      Text(
                        isArabic ? 'المسافر' : 'Passenger',
                        style: AppTypography.getBodyFont(
                          isArabic,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.fieryCoralLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Route with Departure / Arrival badges
          Row(
            children: [
              const Icon(LucideIcons.mapPin, size: 18, color: AppColors.fieryCoral),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isArabic ? trip.routeAr : trip.routeEn,
                  style: AppTypography.getDisplayFont(
                    isArabic,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            isArabic
                ? 'المحطة: ${trip.currentStopNameAr}'
                : 'Current Stop: ${trip.currentStopNameEn}',
            style: AppTypography.getBodyFont(
              isArabic,
              fontSize: 12,
              color: Colors.white70,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 18),

          // Boarded Counter Info & Ratio
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  AppStrings.get('boardedRatio',
                      isArabic: isArabic,
                      params: {'boarded': '$boarded', 'total': '$total'}),
                  style: AppTypography.getBodyFont(
                    isArabic,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '$percent%',
                style: AppTypography.getTimerFont(
                  isArabic,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: percent == 100 ? AppColors.sageEmerald : AppColors.fieryCoral,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Dynamic Coral Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: ratio),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return Stack(
                  children: [
                    Container(
                      height: 10,
                      width: double.infinity,
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                    FractionallySizedBox(
                      widthFactor: value.clamp(0.0, 1.0),
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          gradient: value >= 1.0
                              ? const LinearGradient(colors: [AppColors.sageEmerald, Color(0xFF22C55E)])
                              : AppColors.coralHeroGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
