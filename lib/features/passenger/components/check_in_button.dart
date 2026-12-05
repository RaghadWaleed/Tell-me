import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../models/passenger_model.dart';
import '../../providers/trip_state_provider.dart';

class CheckInButton extends ConsumerStatefulWidget {
  final PassengerModel passenger;
  final bool isArabic;

  const CheckInButton({
    super.key,
    required this.passenger,
    required this.isArabic,
  });

  @override
  ConsumerState<CheckInButton> createState() => _CheckInButtonState();
}

class _CheckInButtonState extends ConsumerState<CheckInButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _handleCheckIn() {
    HapticFeedback.heavyImpact();
    ref.read(tripStateProvider.notifier).passengerCheckIn(widget.passenger.id);
  }

  void _handleUndo() {
    HapticFeedback.lightImpact();
    ref.read(tripStateProvider.notifier).passengerCancelCheckIn(widget.passenger.id);
  }

  @override
  Widget build(BuildContext context) {
    final isBoarded = widget.passenger.isBoarded;
    final isArabic = widget.isArabic;
    final seat = widget.passenger.seat;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(animation),
            child: child,
          ),
        );
      },
      child: isBoarded
          ? _buildCheckedInBadge(seat, isArabic)
          : _buildActiveCheckInCTA(isArabic),
    );
  }

  /// State: Checked in Reassuring Sage Emerald Badge with full-width tap to "نزلت من الباص"
  Widget _buildCheckedInBadge(String seat, bool isArabic) {
    return Container(
      key: const ValueKey('checked_in_badge'),
      height: 60,
      decoration: BoxDecoration(
        color: AppColors.mintTint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.mintBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.sageEmerald.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const Key('stepped_off_button'),
          onTap: _handleUndo,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: AppColors.sageEmerald,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(LucideIcons.check, color: Colors.white, size: 15),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppStrings.get('checkedIn', isArabic: isArabic, params: {'seat': seat}),
                          style: AppTypography.getBodyFont(
                            isArabic,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.sageEmerald,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.roseBorder, width: 1.2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.logOut,
                          size: 14, color: AppColors.crimsonAlert),
                      const SizedBox(width: 5),
                      Text(
                        AppStrings.get('undoCheckIn', isArabic: isArabic),
                        style: AppTypography.getBodyFont(
                          isArabic,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.crimsonAlert,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// State: Thumb-Zone Hero CTA (Fiery Coral 60px height, 18px radius)
  Widget _buildActiveCheckInCTA(bool isArabic) {
    return ScaleTransition(
      key: const ValueKey('active_cta_button'),
      scale: _scaleAnimation,
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          gradient: AppColors.coralHeroGradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppColors.coralShadow,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: _handleCheckIn,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(LucideIcons.bus, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      AppStrings.get('confirmAttendance', isArabic: isArabic),
                      style: AppTypography.getBodyFont(
                        isArabic,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
