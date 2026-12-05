import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/pulsing_ring.dart';
import '../../../core/widgets/tactile_button.dart';
import '../../models/trip_model.dart';
import '../../providers/trip_state_provider.dart';

class UrgentBroadcastCard extends ConsumerStatefulWidget {
  final TripModel trip;
  final bool isArabic;

  const UrgentBroadcastCard({
    super.key,
    required this.trip,
    required this.isArabic,
  });

  @override
  ConsumerState<UrgentBroadcastCard> createState() => _UrgentBroadcastCardState();
}

class _UrgentBroadcastCardState extends ConsumerState<UrgentBroadcastCard> {
  bool _sentRecently = false;

  void _fireBroadcast() async {
    final tripNotifier = ref.read(tripStateProvider.notifier);
    await tripNotifier.triggerUrgentBroadcast(isArabic: widget.isArabic);

    if (!mounted) return;

    setState(() {
      _sentRecently = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.crimsonAlert,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            const Icon(LucideIcons.radio, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                AppStrings.get(
                  'broadcastSent',
                  isArabic: widget.isArabic,
                  params: {'count': '${widget.trip.missingCount}'},
                ),
                style: AppTypography.getBodyFont(
                  widget.isArabic,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _sentRecently = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final missing = widget.trip.missingCount;
    final isUrgent = widget.trip.status == TripStatus.urgentBoarding;

    return Container(
      decoration: BoxDecoration(
        color: isUrgent ? AppColors.roseTint : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isUrgent ? AppColors.roseBorder : AppColors.borderStone,
          width: 1.4,
        ),
        boxShadow: AppColors.cardShadow,
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    PulsingRing(
                      animate: isUrgent || missing > 0,
                      ringColor: AppColors.crimsonAlert,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.roseTint,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.roseBorder),
                        ),
                        child: const Icon(
                          LucideIcons.alertOctagon,
                          color: AppColors.crimsonAlert,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        AppStrings.get('urgentBroadcast', isArabic: widget.isArabic),
                        style: AppTypography.getDisplayFont(
                          widget.isArabic,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.crimsonAlert,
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
                  color: AppColors.roseTint,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.roseBorder),
                ),
                child: Text(
                  widget.isArabic ? '$missing متأخرين' : '$missing Missing',
                  style: AppTypography.getBodyFont(
                    widget.isArabic,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.crimsonAlert,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TactileButton(
            text: _sentRecently
                ? (widget.isArabic ? 'تم إرسال التنبيه ✓' : 'Alert Sent ✓')
                : (widget.isArabic
                    ? 'إرسال إنذار عاجل ($missing)'
                    : 'Dispatch Urgent Alarm ($missing)'),
            icon: LucideIcons.bellRing,
            backgroundColor: AppColors.crimsonAlert,
            gradient: AppColors.urgentGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.crimsonAlert.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
            onPressed: missing == 0 ? null : _fireBroadcast,
            isArabic: widget.isArabic,
          ),
        ],
      ),
    );
  }
}
