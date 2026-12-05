import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/localization/app_strings.dart';
import '../../core/localization/locale_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/tactile_button.dart';
import '../providers/trip_state_provider.dart';

class TripSetupDialog extends ConsumerStatefulWidget {
  const TripSetupDialog({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const TripSetupDialog(),
    );
  }

  @override
  ConsumerState<TripSetupDialog> createState() => _TripSetupDialogState();
}

class _TripSetupDialogState extends ConsumerState<TripSetupDialog> {
  int _selectedDuration = 30;

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(isArabicProvider);
    final tripNotifier = ref.read(tripStateProvider.notifier);

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.warmIvory,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.borderStone,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.peachTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(LucideIcons.sliders, color: AppColors.fieryCoral, size: 20),
              ),
              const SizedBox(width: 10),
              Text(
                AppStrings.get('demoTripSetup', isArabic: isArabic),
                style: AppTypography.getDisplayFont(isArabic, fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderStone),
            ),
            child: Column(
              children: [
                _buildInfoRow(
                  icon: LucideIcons.mapPin,
                  label: isArabic ? 'خط السير' : 'Route',
                  value: isArabic ? 'الرياض ← مكة المكرمة' : 'Riyadh → Makkah',
                  isArabic: isArabic,
                ),
                const Divider(height: 20, color: AppColors.borderStone),
                _buildInfoRow(
                  icon: LucideIcons.bus,
                  label: isArabic ? 'الحافلة' : 'Bus ID',
                  value: isArabic ? 'حافلة #204 - الرائد VIP' : 'Al-Raed Bus #204 (VIP)',
                  isArabic: isArabic,
                ),
                const Divider(height: 20, color: AppColors.borderStone),
                _buildInfoRow(
                  icon: LucideIcons.users,
                  label: isArabic ? 'سعة الحافلة' : 'Capacity',
                  value: isArabic ? '45 راكب (40 صاعدين، 5 متأخرين)' : '45 Seats (40 Boarded, 5 Missing)',
                  isArabic: isArabic,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            isArabic ? 'مدة مؤقت الاستراحة الافتراضية' : 'Default Rest Stop Duration',
            style: AppTypography.getBodyFont(isArabic, fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Row(
            children: [15, 25, 30, 45].map((dur) {
              final isSel = _selectedDuration == dur;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedDuration = dur),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSel ? AppColors.fieryCoral : AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSel ? AppColors.fieryCoral : AppColors.borderStone,
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$dur ${isArabic ? 'د' : 'm'}',
                      style: AppTypography.getBodyFont(
                        isArabic,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isSel ? Colors.white : AppColors.deepCharcoal,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          TactileButton(
            text: isArabic ? 'إعادة ضبط الرحلة وبدء الاستراحة' : 'Reset Trip & Launch Break',
            icon: LucideIcons.refreshCw,
            onPressed: () {
              tripNotifier.resetDemoTrip();
              tripNotifier.startBreak(_selectedDuration, isArabic: isArabic);
              Navigator.pop(context);
            },
            isArabic: isArabic,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required bool isArabic,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.fieryCoral),
        const SizedBox(width: 10),
        Text(
          label,
          style: AppTypography.getBodyFont(isArabic, fontSize: 13, color: AppColors.charcoalMuted),
        ),
        const Spacer(),
        Text(
          value,
          style: AppTypography.getBodyFont(isArabic, fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
