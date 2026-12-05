import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/localization/app_strings.dart';
import '../../core/localization/locale_provider.dart';
import '../../core/services/tour_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/announcement_center_sheet.dart';
import '../../core/widgets/coach_mark_tour.dart';
import '../../core/widgets/in_app_alert_banner.dart';
import '../../core/widgets/language_toggle_pill.dart';
import '../onboarding/trip_setup_dialog.dart';
import '../providers/trip_state_provider.dart';
import 'components/driver_header_card.dart';
import 'components/passenger_manifest_view.dart';
import 'components/rest_timer_controller.dart';
import 'components/urgent_broadcast_card.dart';
import 'trip_info_survey_screen.dart';

class DriverDashboardScreen extends ConsumerStatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  ConsumerState<DriverDashboardScreen> createState() =>
      _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends ConsumerState<DriverDashboardScreen> {
  final GlobalKey _surveyCardKey = GlobalKey();
  final GlobalKey _timerCardKey = GlobalKey();
  final GlobalKey _broadcastCardKey = GlobalKey();
  final GlobalKey _manifestCardKey = GlobalKey();
  bool _showTour = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final enabled = ref.read(autoTourEnabledProvider);
      if (enabled && !TourStorageService.hasSeen('driver')) {
        setState(() => _showTour = true);
      }
    });
  }

  void _finishTour() {
    TourStorageService.markSeen('driver');
    setState(() => _showTour = false);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(isArabicProvider);
    final trip = ref.watch(tripStateProvider);
    final unreadCount = trip.unreadAnnouncementsCount;

    final tourSteps = [
      TourStepItem(
        targetKey: _surveyCardKey,
        icon: LucideIcons.fileSpreadsheet,
        titleAr: '1. ملف واستبيان الرحلة',
        titleEn: '1. Trip Survey & Info File',
        descriptionAr:
            'أدخل هنا اسم السائق ورقم الجوال والمطاعم والوصول، أو ارفع ملف رحلة كامل؛ المساعد الذكي لن يجيب إلا من هذه البيانات.',
        descriptionEn:
            'Enter driver info, restaurants, and arrival times or upload a full trip file; AI answers are strictly locked to it.',
      ),
      TourStepItem(
        targetKey: _timerCardKey,
        icon: LucideIcons.timer,
        titleAr: '2. إدارة مؤقت الاستراحة',
        titleEn: '2. Rest Timer Control',
        descriptionAr:
            'ابدأ الاستراحة أو مدّدها (+5 دقائق) أو أنهِها؛ وسيتم إشعار جميع الركاب وجدولة منبهات ما قبل التحرك تلقائياً.',
        descriptionEn:
            'Start, extend (+5 mins), or end the break. All passengers receive live updates and scheduled departure alarms.',
      ),
      TourStepItem(
        targetKey: _broadcastCardKey,
        icon: LucideIcons.bellRing,
        titleAr: '3. إنذار عاجل للمتأخرين',
        titleEn: '3. Urgent Late Alert',
        descriptionAr:
            'بضغطة واحدة ترسل تنبيهاً صوتياً واهتزازاً عاجلاً لكل الركاب الذين لم يؤكدوا صعودهم بعد.',
        descriptionEn:
            'Tap once to send an urgent sound & vibration alarm to all passengers who have not confirmed boarding yet.',
      ),
      TourStepItem(
        targetKey: _manifestCardKey,
        icon: LucideIcons.users,
        titleAr: '4. كشف الركاب الفوري',
        titleEn: '4. Live Passenger Manifest',
        descriptionAr:
            'يعرض تبويب «متأخرين» أولاً بنقرة واحدة لتعرف من بقي خارج الحافلة وتحضّره يدوياً عند الحاجة.',
        descriptionEn:
            'Defaults to Missing passengers with 1-tap tabs to filter Boarded or All and manually check anyone in.',
      ),
    ];

    return InAppAlertOverlay(
      child: CoachMarkTourOverlay(
        isActive: _showTour,
        isArabic: isArabic,
        steps: tourSteps,
        onComplete: _finishTour,
        child: Scaffold(
          backgroundColor: AppColors.warmIvory,
          appBar: AppBar(
            backgroundColor: AppColors.warmIvory,
            elevation: 0,
            titleSpacing: 0,
            leading: IconButton(
              icon: Icon(
                isArabic ? LucideIcons.arrowRight : LucideIcons.arrowLeft,
                color: AppColors.deepCharcoal,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              isArabic ? 'لوحة القيادة' : 'Driver Command',
              style: AppTypography.getDisplayFont(
                isArabic,
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.deepCharcoal,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                key: const Key('driver_tour_help'),
                tooltip: isArabic ? 'عرض الإرشادات' : 'Show Guide',
                icon: const Icon(LucideIcons.helpCircle,
                    color: AppColors.fieryCoral, size: 20),
                onPressed: () => setState(() => _showTour = true),
              ),
              IconButton(
                tooltip: isArabic ? 'إعداد التجربة' : 'Demo Setup',
                icon: const Icon(LucideIcons.sliders,
                    color: AppColors.deepCharcoal, size: 19),
                onPressed: () => TripSetupDialog.show(context),
              ),
              const LanguageTogglePill(),
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.bell,
                        color: AppColors.deepCharcoal, size: 21),
                    onPressed: () {
                      ref
                          .read(tripStateProvider.notifier)
                          .markAllAnnouncementsRead();
                      AnnouncementCenterSheet.show(context);
                    },
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.fieryCoral,
                          shape: BoxShape.circle,
                        ),
                        constraints:
                            const BoxConstraints(minWidth: 16, minHeight: 16),
                        alignment: Alignment.center,
                        child: Text(
                          '$unreadCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 2),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. High-Contrast Charcoal Header Command Card
                  DriverHeaderCard(trip: trip, isArabic: isArabic),
                  const SizedBox(height: 14),

                  // 2. Driver Trip Survey & Full File Upload Card
                  InkWell(
                    key: _surveyCardKey,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TripInfoSurveyScreen(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFF6F3), Color(0xFFFFECE7)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.peachBorder,
                          width: 1.3,
                        ),
                        boxShadow: AppColors.cardShadow,
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: AppColors.coralHeroGradient,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              LucideIcons.fileSpreadsheet,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.get('tripSurveyTitle',
                                      isArabic: isArabic),
                                  style: AppTypography.getDisplayFont(
                                    isArabic,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  trip.uploadedFileName != null
                                      ? (isArabic
                                          ? 'الملف المرفوع: ${trip.uploadedFileName}'
                                          : 'Uploaded file: ${trip.uploadedFileName}')
                                      : AppStrings.get('tripSurveySubtitle',
                                          isArabic: isArabic),
                                  style: AppTypography.getBodyFont(
                                    isArabic,
                                    fontSize: 11,
                                    color: AppColors.charcoalMuted,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            isArabic
                                ? LucideIcons.chevronLeft
                                : LucideIcons.chevronRight,
                            color: AppColors.fieryCoral,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Rest Stop & Departure Timer Controller
                  Container(
                    key: _timerCardKey,
                    child:
                        RestTimerController(trip: trip, isArabic: isArabic),
                  ),
                  const SizedBox(height: 16),

                  // 4. One-Tap Urgent Broadcast Card
                  Container(
                    key: _broadcastCardKey,
                    child:
                        UrgentBroadcastCard(trip: trip, isArabic: isArabic),
                  ),
                  const SizedBox(height: 16),

                  // 5. Interactive Passenger Manifest
                  Container(
                    key: _manifestCardKey,
                    child: PassengerManifestView(
                        trip: trip, isArabic: isArabic),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
