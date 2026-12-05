import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/localization/app_strings.dart';
import '../../core/localization/locale_provider.dart';
import '../../core/services/tour_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/coach_mark_tour.dart';
import '../../core/widgets/language_toggle_pill.dart';
import '../driver/driver_dashboard_screen.dart';
import '../passenger/passenger_dashboard_screen.dart';
import '../providers/trip_state_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final TextEditingController _codeController;
  final TextEditingController _seatController = TextEditingController();
  String? _validationError;

  final GlobalKey _driverCardKey = GlobalKey();
  final GlobalKey _passengerCardKey = GlobalKey();
  bool _showTour = false;

  @override
  void initState() {
    super.initState();
    final trip = ref.read(tripStateProvider);
    _codeController = TextEditingController(text: trip.tripCode);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final enabled = ref.read(autoTourEnabledProvider);
      if (enabled && !TourStorageService.hasSeen('onboarding')) {
        setState(() => _showTour = true);
      }
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    _seatController.dispose();
    super.dispose();
  }

  void _finishTour() {
    TourStorageService.markSeen('onboarding');
    setState(() => _showTour = false);
  }

  void _navigateToDriver() {
    HapticFeedback.mediumImpact();
    setState(() => _validationError = null);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const DriverDashboardScreen()),
    );
  }

  void _navigateToPassenger() {
    final isArabic = ref.read(isArabicProvider);
    final result = ref.read(tripStateProvider.notifier).joinTripAsPassenger(
          rawTripCode: _codeController.text,
          rawSeat: _seatController.text,
          isArabic: isArabic,
        );

    if (!result.isValid) {
      HapticFeedback.heavyImpact();
      setState(() {
        _validationError = result.errorMessage;
      });
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _validationError = null);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PassengerDashboardScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(isArabicProvider);
    final trip = ref.watch(tripStateProvider);

    final tourSteps = [
      TourStepItem(
        targetKey: _driverCardKey,
        icon: LucideIcons.bus,
        titleAr: '1. بوابة السائق',
        titleEn: '1. Driver Control',
        descriptionAr:
            'من هنا يدير السائق مؤقت الاستراحة، يرفع ملف الرحلة، ويتابع من صعد ومن تأخر لحظة بلحظة.',
        descriptionEn:
            'Drivers manage rest timers, upload the trip info file, and track boarded vs. missing passengers.',
      ),
      TourStepItem(
        targetKey: _passengerCardKey,
        icon: LucideIcons.userCheck,
        titleAr: '2. دخول المسافر برقم المقعد',
        titleEn: '2. Join with Seat Number',
        descriptionAr:
            'أدخل رمز الرحلة ورقم مقعدك (من 1 إلى 45) لمتابعة العداد وتلقي التنبيهات وتأكيد صعودك بضغطة زر.',
        descriptionEn:
            'Enter the trip code and your seat (1–45) to follow the live timer, receive alerts, and confirm boarding.',
      ),
    ];

    return CoachMarkTourOverlay(
      isActive: _showTour,
      isArabic: isArabic,
      steps: tourSteps,
      onComplete: _finishTour,
      child: Scaffold(
        backgroundColor: AppColors.warmIvory,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 32)
                        .clamp(0.0, double.infinity),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Top Bar: Bus ID + Tour Replay + Language Toggle
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceWhite,
                                borderRadius: BorderRadius.circular(20),
                                border:
                                    Border.all(color: AppColors.borderStone),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(LucideIcons.bus,
                                      size: 14, color: AppColors.fieryCoral),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      trip.busId,
                                      style: AppTypography.getBodyFont(
                                        isArabic,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.deepCharcoal,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            key: const Key('onboarding_tour_help'),
                            onTap: () => setState(() => _showTour = true),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.peachTint,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: AppColors.peachBorder),
                              ),
                              child: const Icon(
                                LucideIcons.helpCircle,
                                size: 16,
                                color: AppColors.fieryCoral,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const LanguageTogglePill(),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // Official Brand Logo
                      Column(
                        children: [
                          Center(
                            child: Hero(
                              tag: 'app_logo',
                              child: Container(
                                constraints: const BoxConstraints(
                                    maxHeight: 130, maxWidth: 240),
                                child: Image.asset(
                                  'assets/images/logo.png',
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'TELL ME',
                                          style: AppTypography.getDisplayFont(
                                            false,
                                            fontSize: 34,
                                            fontWeight: FontWeight.w900,
                                            color: AppColors.deepCharcoal,
                                          ),
                                        ),
                                        Text(
                                          'أخبرني',
                                          style: AppTypography.getDisplayFont(
                                            true,
                                            fontSize: 26,
                                            fontWeight: FontWeight.w900,
                                            color: AppColors.deepCharcoal,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppStrings.get('tagline', isArabic: isArabic),
                            textAlign: TextAlign.center,
                            style: AppTypography.getBodyFont(
                              isArabic,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.charcoalMuted,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Role Selection + Validated Passenger Join Form
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Driver Card
                          Container(
                            key: _driverCardKey,
                            child: _buildCleanRoleButton(
                              title:
                                  AppStrings.get('driver', isArabic: isArabic),
                              badge:
                                  '${trip.boardedCount}/${trip.totalSeats}',
                              icon: LucideIcons.bus,
                              isPrimary: true,
                              onTap: _navigateToDriver,
                              isArabic: isArabic,
                            ),
                          ),

                          const SizedBox(height: 14),

                          // 2. Passenger Join Card with Strict Seat & Trip Code Validation
                          Container(
                            key: _passengerCardKey,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceWhite,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: _validationError != null
                                    ? AppColors.crimsonAlert
                                    : AppColors.borderStone,
                                width: 1.5,
                              ),
                              boxShadow: AppColors.cardShadow,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: AppColors.peachTint,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: const Icon(
                                        LucideIcons.user,
                                        color: AppColors.fieryCoral,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        AppStrings.get('passenger',
                                            isArabic: isArabic),
                                        style: AppTypography.getDisplayFont(
                                          isArabic,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.deepCharcoal,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.peachTint,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '1 - ${trip.totalSeats}',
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
                                const SizedBox(height: 12),

                                // Trip Code & Seat Number Inputs
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: TextField(
                                        key: const Key('trip_code_field'),
                                        controller: _codeController,
                                        style: AppTypography.getTimerFont(
                                          isArabic,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.deepCharcoal,
                                        ),
                                        onChanged: (_) {
                                          if (_validationError != null) {
                                            setState(
                                                () => _validationError = null);
                                          }
                                        },
                                        decoration: InputDecoration(
                                          labelText: AppStrings.get(
                                              'enterTripCode',
                                              isArabic: isArabic),
                                          hintText: trip.tripCode,
                                          isDense: true,
                                          prefixIcon: const Icon(
                                            LucideIcons.keyRound,
                                            size: 16,
                                            color: AppColors.charcoalMuted,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 10, vertical: 12),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      flex: 2,
                                      child: TextField(
                                        key: const Key('seat_number_field'),
                                        controller: _seatController,
                                        keyboardType: TextInputType.number,
                                        maxLength: 2,
                                        onSubmitted: (_) =>
                                            _navigateToPassenger(),
                                        onChanged: (_) {
                                          if (_validationError != null) {
                                            setState(
                                                () => _validationError = null);
                                          }
                                        },
                                        style: AppTypography.getTimerFont(
                                          isArabic,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.fieryCoral,
                                        ),
                                        textAlign: TextAlign.center,
                                        decoration: InputDecoration(
                                          counterText: '',
                                          labelText:
                                              isArabic ? 'المقعد' : 'Seat',
                                          hintText: '14',
                                          isDense: true,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 10, vertical: 12),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                if (_validationError != null) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    key: const Key('seat_validation_error'),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 9),
                                    decoration: BoxDecoration(
                                      color: AppColors.roseTint,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: AppColors.crimsonAlert,
                                          width: 1.2),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          LucideIcons.alertCircle,
                                          size: 16,
                                          color: AppColors.crimsonAlert,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _validationError!,
                                            style: AppTypography.getBodyFont(
                                              isArabic,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.crimsonAlert,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 12),

                                SizedBox(
                                  height: 50,
                                  child: ElevatedButton.icon(
                                    key: const Key('passenger_join_button'),
                                    onPressed: _navigateToPassenger,
                                    icon: Icon(
                                      isArabic
                                          ? LucideIcons.arrowLeft
                                          : LucideIcons.arrowRight,
                                      size: 18,
                                    ),
                                    label: Text(
                                      isArabic
                                          ? 'دخول المسافر وتأكيد المقعد'
                                          : 'Enter Trip as Passenger',
                                      style: AppTypography.getBodyFont(
                                        isArabic,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCleanRoleButton({
    required String title,
    required String badge,
    required IconData icon,
    required bool isPrimary,
    required VoidCallback onTap,
    required bool isArabic,
  }) {
    final bgColor = isPrimary ? AppColors.deepCharcoal : AppColors.surfaceWhite;
    final fgColor = isPrimary ? Colors.white : AppColors.deepCharcoal;
    final borderColor =
        isPrimary ? AppColors.deepCharcoal : AppColors.borderStone;

    return Container(
      height: 76,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: isPrimary ? AppColors.elevatedShadow : AppColors.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isPrimary
                        ? Colors.white.withValues(alpha: 0.12)
                        : AppColors.peachTint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: isPrimary ? Colors.white : AppColors.fieryCoral,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.getDisplayFont(
                      isArabic,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: fgColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isPrimary
                        ? AppColors.fieryCoral.withValues(alpha: 0.3)
                        : AppColors.peachTint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badge,
                    style: AppTypography.getTimerFont(
                      isArabic,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isPrimary
                          ? AppColors.fieryCoralLight
                          : AppColors.fieryCoral,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isArabic ? LucideIcons.arrowLeft : LucideIcons.arrowRight,
                  color: isPrimary ? Colors.white60 : AppColors.charcoalSubtle,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
