import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/tactile_button.dart';
import '../../models/trip_model.dart';
import '../../providers/trip_state_provider.dart';

class RestTimerController extends ConsumerStatefulWidget {
  final TripModel trip;
  final bool isArabic;

  const RestTimerController({
    super.key,
    required this.trip,
    required this.isArabic,
  });

  @override
  ConsumerState<RestTimerController> createState() => _RestTimerControllerState();
}

class _RestTimerControllerState extends ConsumerState<RestTimerController> {
  int _selectedMinutes = 30;

  void _showCustomDurationDialog() {
    int tempMinutes = _selectedMinutes;
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.warmIvory,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                AppStrings.get('customDuration', isArabic: widget.isArabic),
                style: AppTypography.getDisplayFont(widget.isArabic, fontSize: 18, fontWeight: FontWeight.w800),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$tempMinutes ${AppStrings.get('minutes', isArabic: widget.isArabic)}',
                    style: AppTypography.getTimerFont(
                      widget.isArabic,
                      fontSize: 36,
                      color: AppColors.fieryCoral,
                    ),
                  ),
                  Slider(
                    value: tempMinutes.toDouble(),
                    min: 5,
                    max: 90,
                    divisions: 17,
                    activeColor: AppColors.fieryCoral,
                    inactiveColor: AppColors.borderStone,
                    onChanged: (val) {
                      setDialogState(() {
                        tempMinutes = val.toInt();
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    widget.isArabic ? 'إلغاء' : 'Cancel',
                    style: const TextStyle(color: AppColors.charcoalMuted),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedMinutes = tempMinutes;
                    });
                    Navigator.pop(context);
                  },
                  child: Text(widget.isArabic ? 'تأكيد' : 'Set'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    final isArabic = widget.isArabic;
    final tripNotifier = ref.read(tripStateProvider.notifier);
    final isBreakActive = trip.status == TripStatus.restStopActive ||
        trip.status == TripStatus.urgentBoarding;

    final remaining = trip.remainingDuration;
    final minutes = remaining.inMinutes;
    final seconds = remaining.inSeconds % 60;
    final formattedTime =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isBreakActive ? AppColors.peachBorder : AppColors.borderStone,
          width: 1.4,
        ),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with icon & badge (Responsive)
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isBreakActive ? AppColors.peachTint : AppColors.warmIvoryDarker,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        LucideIcons.timer,
                        color: isBreakActive ? AppColors.fieryCoral : AppColors.deepCharcoal,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppStrings.get('restControllerTitle', isArabic: isArabic),
                        style: AppTypography.getDisplayFont(
                          isArabic,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isBreakActive)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.peachTint,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.peachBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.fieryCoral,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isArabic ? 'سارية' : 'Active',
                        style: AppTypography.getBodyFont(
                          isArabic,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.fieryCoral,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),

          // Presets or Live Countdown Display
          if (isBreakActive) ...[
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: trip.isTimerUrgent ? AppColors.roseTint : AppColors.peachTint,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: trip.isTimerUrgent ? AppColors.roseBorder : AppColors.peachBorder,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      formattedTime,
                      style: AppTypography.getTimerFont(
                        isArabic,
                        fontSize: 34,
                        color: trip.isTimerUrgent ? AppColors.crimsonAlert : AppColors.fieryCoral,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      tripNotifier.extendBreak(5);
                    },
                    icon: const Icon(LucideIcons.plus, size: 13, color: AppColors.fieryCoral),
                    label: Text(
                      AppStrings.get('extendTime', isArabic: isArabic),
                      style: AppTypography.getBodyFont(
                        isArabic,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.fieryCoral,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      side: const BorderSide(color: AppColors.fieryCoral, width: 1.2),
                      backgroundColor: Colors.white,
                      minimumSize: Size.zero,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TactileButton(
              text: AppStrings.get('endBreak', isArabic: isArabic),
              icon: LucideIcons.flag,
              backgroundColor: AppColors.deepCharcoal,
              gradient: AppColors.charcoalCommandGradient,
              onPressed: () {
                tripNotifier.endBreak();
              },
              isArabic: isArabic,
            ),
          ] else ...[
            // Preset Chips
            Row(
              children: [15, 30, 45].map((dur) {
                final isSelected = _selectedMinutes == dur;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: InkWell(
                      onTap: () => setState(() => _selectedMinutes = dur),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.peachTint : AppColors.surfaceWhite,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected ? AppColors.fieryCoral : AppColors.borderStone,
                            width: isSelected ? 2.0 : 1.2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$dur ${isArabic ? 'د' : 'm'}',
                          style: AppTypography.getBodyFont(
                            isArabic,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isSelected ? AppColors.fieryCoral : AppColors.deepCharcoal,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList()
                ..add(
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: InkWell(
                        onTap: _showCustomDurationDialog,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: ![15, 30, 45].contains(_selectedMinutes)
                                ? AppColors.peachTint
                                : AppColors.surfaceWhite,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: ![15, 30, 45].contains(_selectedMinutes)
                                  ? AppColors.fieryCoral
                                  : AppColors.borderStone,
                              width: ![15, 30, 45].contains(_selectedMinutes) ? 2.0 : 1.2,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            isArabic ? 'مخصص' : 'Custom',
                            style: AppTypography.getBodyFont(
                              isArabic,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: ![15, 30, 45].contains(_selectedMinutes)
                                  ? AppColors.fieryCoral
                                  : AppColors.deepCharcoal,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ),
            const SizedBox(height: 14),
            TactileButton(
              text: isArabic
                  ? '${AppStrings.get('startBreak', isArabic: isArabic)} ($_selectedMinutes دقيقة)'
                  : '${AppStrings.get('startBreak', isArabic: isArabic)} ($_selectedMinutes mins)',
              icon: LucideIcons.playCircle,
              onPressed: () {
                tripNotifier.startBreak(_selectedMinutes, isArabic: isArabic);
              },
              isArabic: isArabic,
            ),
          ],
        ],
      ),
    );
  }
}
