import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/localization/locale_provider.dart';
import '../../core/services/tour_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/announcement_center_sheet.dart';
import '../../core/widgets/coach_mark_tour.dart';
import '../../core/widgets/in_app_alert_banner.dart';
import '../../core/widgets/language_toggle_pill.dart';
import '../driver/driver_dashboard_screen.dart';
import '../providers/trip_state_provider.dart';
import 'components/ai_chat_sheet.dart';
import 'components/check_in_button.dart';
import 'components/passenger_hero_card.dart';

class PassengerDashboardScreen extends ConsumerStatefulWidget {
  const PassengerDashboardScreen({super.key});

  @override
  ConsumerState<PassengerDashboardScreen> createState() =>
      _PassengerDashboardScreenState();
}

class _PassengerDashboardScreenState
    extends ConsumerState<PassengerDashboardScreen> {
  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _checkInKey = GlobalKey();
  final GlobalKey _aiBannerKey = GlobalKey();
  final GlobalKey _offlineBadgeKey = GlobalKey();
  bool _showTour = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final enabled = ref.read(autoTourEnabledProvider);
      if (enabled && !TourStorageService.hasSeen('passenger')) {
        setState(() => _showTour = true);
      }
    });
  }

  void _finishTour() {
    TourStorageService.markSeen('passenger');
    setState(() => _showTour = false);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(isArabicProvider);
    final trip = ref.watch(tripStateProvider);
    final currentPassenger = trip.currentPassenger;
    final unreadCount = trip.unreadAnnouncementsCount;
    final isOffline = trip.isOfflineMode;

    final tourSteps = [
      TourStepItem(
        targetKey: _heroKey,
        icon: LucideIcons.timer,
        titleAr: '1. العداد التنازلي للاستراحة',
        titleEn: '1. Live Rest Timer',
        descriptionAr:
            'هنا يظهر الوقت المتبقي للعودة إلى الحافلة. قبل النهاية بدقيقتين سيصلك تنبيه صوتي واهتزاز متكرر.',
        descriptionEn:
            'Shows the exact time left before departure. Two minutes before the end, you get sound & vibration alerts.',
      ),
      TourStepItem(
        targetKey: _checkInKey,
        icon: LucideIcons.checkCircle2,
        titleAr: '2. زر «صعدت الباص»',
        titleEn: '2. Confirm Boarding Button',
        descriptionAr:
            'فور عودتك لمقعدك اضغط هذا الزر مرة واحدة؛ يتحول للأخضر ويؤكد حضورك عند السائق فوراً.',
        descriptionEn:
            'Tap this button once back at your seat. It turns green and updates the driver manifest instantly.',
      ),
      TourStepItem(
        targetKey: _aiBannerKey,
        icon: LucideIcons.sparkles,
        titleAr: '3. مساعد أخبرني الذكي',
        titleEn: '3. Smart Trip Assistant',
        descriptionAr:
            'اسأله عن وقت التحرك أو المطاعم أو الخدمات؛ يجيبك بسطر واحد من ملف الرحلة أو يعرض لك رقم السائق.',
        descriptionEn:
            'Ask about departure time, food, or facilities. Replies in one line from the trip file or gives the driver phone.',
      ),
      TourStepItem(
        targetKey: _offlineBadgeKey,
        icon: LucideIcons.wifiOff,
        titleAr: '4. وضع الطوارئ دون إنترنت',
        titleEn: '4. Offline Emergency Mode',
        descriptionAr:
            'إذا انقطعت الشبكة أثناء السفر يظل المؤقت يعمل وتظهر لك الأسئلة الشائعة ورقم السائق هنا.',
        descriptionEn:
            'Even without internet, the timer continues and local FAQs plus driver phone appear right here.',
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
              isArabic ? 'شاشة المسافر' : 'Passenger View',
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
                key: const Key('passenger_tour_help'),
                tooltip: isArabic ? 'عرض الإرشادات' : 'Show Guide',
                icon: const Icon(LucideIcons.helpCircle,
                    color: AppColors.fieryCoral, size: 20),
                onPressed: () => setState(() => _showTour = true),
              ),
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.peachTint,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.peachBorder),
                  ),
                  child: const Icon(LucideIcons.sparkles,
                      color: AppColors.fieryCoral, size: 15),
                ),
                onPressed: () => AiChatSheet.show(context),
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
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Passenger Identity Card & Switch to Driver Quick Pill
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceWhite,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: AppColors.borderStone, width: 1.2),
                            boxShadow: AppColors.cardShadow,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: currentPassenger?.isBoarded == true
                                      ? AppColors.mintTint
                                      : AppColors.peachTint,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: currentPassenger?.isBoarded == true
                                        ? AppColors.mintBorder
                                        : AppColors.peachBorder,
                                    width: 1.2,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    currentPassenger?.seat ?? '-',
                                    style: AppTypography.getTimerFont(
                                      isArabic,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: currentPassenger?.isBoarded == true
                                          ? AppColors.sageEmerald
                                          : AppColors.fieryCoral,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      currentPassenger?.getName(isArabic) ?? '',
                                      style: AppTypography.getBodyFont(
                                        isArabic,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.deepCharcoal,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isArabic
                                          ? '${trip.busId} • مقعد ${currentPassenger?.seat ?? '-'}'
                                          : '${trip.busId} • Seat ${currentPassenger?.seat ?? '-'}',
                                      style: AppTypography.getBodyFont(
                                        isArabic,
                                        fontSize: 11,
                                        color: AppColors.charcoalMuted,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            const DriverDashboardScreen()),
                                  );
                                },
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.deepCharcoal,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(LucideIcons.bus,
                                          size: 13, color: Colors.white),
                                      const SizedBox(width: 4),
                                      Text(
                                        isArabic ? 'السائق' : 'Driver',
                                        style: AppTypography.getBodyFont(
                                          isArabic,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // AI Assistant Prompt Banner
                        InkWell(
                          key: _aiBannerKey,
                          onTap: () => AiChatSheet.show(context),
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFF6F3), Color(0xFFFFECE7)],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                  color: AppColors.peachBorder, width: 1.2),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: const BoxDecoration(
                                    gradient: AppColors.coralHeroGradient,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(LucideIcons.sparkles,
                                      color: Colors.white, size: 16),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isArabic
                                            ? 'مساعد أخبرني الذكي (Gemini)'
                                            : 'Tell Me AI Assistant (Gemini)',
                                        style: AppTypography.getBodyFont(
                                          isArabic,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.deepCharcoal,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        isArabic
                                            ? 'إجابة فورية بسطر واحد من ملف وبيانات الرحلة'
                                            : '1-line answers strictly from trip file & survey',
                                        style: AppTypography.getBodyFont(
                                          isArabic,
                                          fontSize: 11,
                                          color: AppColors.charcoalMuted,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  isArabic
                                      ? LucideIcons.chevronLeft
                                      : LucideIcons.chevronRight,
                                  size: 18,
                                  color: AppColors.fieryCoral,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Dynamic Status Hero Card
                        Container(
                          key: _heroKey,
                          child:
                              PassengerHeroCard(trip: trip, isArabic: isArabic),
                        ),
                        const SizedBox(height: 12),

                        // Distinct Offline Local Emergency Badge & Toggle
                        InkWell(
                          key: _offlineBadgeKey,
                          onTap: () => ref
                              .read(tripStateProvider.notifier)
                              .toggleOfflineMode(),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isOffline
                                  ? AppColors.amberTint
                                  : AppColors.mintTint,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isOffline
                                    ? AppColors.warmMarigold
                                    : AppColors.mintBorder,
                                width: 1.4,
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      isOffline
                                          ? LucideIcons.wifiOff
                                          : LucideIcons.shieldCheck,
                                      size: 16,
                                      color: isOffline
                                          ? AppColors.amberLate
                                          : AppColors.sageEmerald,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        isOffline
                                            ? (isArabic
                                                ? 'وضع الطوارئ المحلي نشط (دون إنترنت) • المؤقت والتنبيهات تعمل'
                                                : 'Offline Emergency Mode Active • Local timer & alarms running')
                                            : (isArabic
                                                ? 'متصل بالرحلة • وضع الطوارئ المحلي جاهز عند انقطاع الشبكة'
                                                : 'Online • Local Offline Emergency Ready'),
                                        style: AppTypography.getBodyFont(
                                          isArabic,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: isOffline
                                              ? AppColors.amberLate
                                              : AppColors.sageEmerald,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        isOffline
                                            ? (isArabic ? 'إيقاف' : 'Online')
                                            : (isArabic
                                                ? 'محاكاة انقطاع'
                                                : 'Test Offline'),
                                        style: AppTypography.getBodyFont(
                                          isArabic,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.deepCharcoal,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (isOffline) ...[
                                  const Divider(
                                      height: 16,
                                      color: AppColors.warmMarigold),
                                  Align(
                                    alignment: isArabic
                                        ? Alignment.centerRight
                                        : Alignment.centerLeft,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isArabic
                                              ? '📋 معلومات الطوارئ والأسئلة الشائعة المحفوظة محلياً:'
                                              : '📋 Cached Local Offline FAQs & Driver Contact:',
                                          style: AppTypography.getBodyFont(
                                            isArabic,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.deepCharcoal,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          isArabic
                                              ? '• موعد المغادرة: ${trip.departureTime} | الوصول: ${trip.arrivalTime}\n• هاتف السائق (${trip.driverNameAr}): ${trip.driverPhone}\n• المطاعم: ${trip.restaurantsInfoAr}'
                                              : '• Departure: ${trip.departureTime} | Arrival: ${trip.arrivalTime}\n• Driver (${trip.driverNameEn}): ${trip.driverPhone}\n• Restaurants: ${trip.restaurantsInfoEn}',
                                          style: AppTypography.getBodyFont(
                                            isArabic,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.deepCharcoal,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Trip Route & Summary Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceWhite,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: AppColors.borderStone, width: 1.2),
                            boxShadow: AppColors.cardShadow,
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  const Icon(LucideIcons.mapPin,
                                      size: 18, color: AppColors.fieryCoral),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      isArabic ? trip.routeAr : trip.routeEn,
                                      style: AppTypography.getBodyFont(
                                        isArabic,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.peachTint,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      trip.tripCode,
                                      style: AppTypography.getTimerFont(
                                        isArabic,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.fieryCoral,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(
                                  height: 20, color: AppColors.borderStone),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: _buildTripMiniMeta(
                                      icon: LucideIcons.userCheck,
                                      label: isArabic
                                          ? 'حالة الحضور'
                                          : 'Attendance',
                                      value: currentPassenger?.isBoarded == true
                                          ? (isArabic ? 'صاعد ✓' : 'Boarded ✓')
                                          : (isArabic ? 'لم يصعد' : 'Missing'),
                                      color: currentPassenger?.isBoarded == true
                                          ? AppColors.sageEmerald
                                          : AppColors.amberLate,
                                      isArabic: isArabic,
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildTripMiniMeta(
                                      icon: LucideIcons.users,
                                      label: isArabic
                                          ? 'ركاب الحافلة'
                                          : 'Passengers',
                                      value:
                                          '${trip.boardedCount}/${trip.totalSeats}',
                                      color: AppColors.deepCharcoal,
                                      isArabic: isArabic,
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildTripMiniMeta(
                                      icon: LucideIcons.phoneCall,
                                      label:
                                          isArabic ? 'هاتف السائق' : 'Driver',
                                      value: trip.driverPhone,
                                      color: AppColors.fieryCoral,
                                      isArabic: isArabic,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),

                // Fixed Thumb-Zone Hero CTA at bottom
                if (currentPassenger != null)
                  Container(
                    key: _checkInKey,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.warmIvory,
                      border: const Border(
                        top:
                            BorderSide(color: AppColors.borderStone, width: 1.0),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.deepCharcoal.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: CheckInButton(
                      passenger: currentPassenger,
                      isArabic: isArabic,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTripMiniMeta({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required bool isArabic,
  }) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                value,
                style: AppTypography.getBodyFont(
                  isArabic,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.getBodyFont(
            isArabic,
            fontSize: 11,
            color: AppColors.charcoalMuted,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
