import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_strings.dart';
import '../../core/localization/locale_provider.dart';
import '../../core/services/notification_service.dart';
import '../models/passenger_model.dart';
import '../models/announcement_model.dart';
import '../models/trip_model.dart';

class SeatValidationResult {
  final bool isValid;
  final String? errorMessage;
  final String? normalizedSeat;

  const SeatValidationResult({
    required this.isValid,
    this.errorMessage,
    this.normalizedSeat,
  });
}

class TripStateNotifier extends StateNotifier<TripModel> {
  final Ref _ref;
  Timer? _tickerTimer;
  final NotificationAlertService _notificationService = NotificationAlertService();
  bool _twoMinInitialAlertSent = false;

  TripStateNotifier(this._ref) : super(_generateInitialTrip()) {
    _startTickerIfNeeded();
    if (state.breakEndTime != null) {
      _notificationService.scheduleOfflineAlarms(
        breakEndTime: state.breakEndTime!,
        isArabic: _isArabic,
      );
    }
  }

  bool get _isArabic => _ref.read(isArabicProvider);

  static TripModel _generateInitialTrip() {
    // 45 seats total (matching Workshop 04 spec: seats 1..45).
    // 40 boarded, 5 missing including Seat 14 (normal test) & Seat 45 (boundary test).
    const missingSeats = {8, 14, 22, 35, 45};
    const sampleNamesAr = [
      'محمد القحطاني',
      'عبدالله الشهري',
      'سلطان الحربي',
      'فيصل المطيري',
      'نورة السبيعي',
      'منى الزهراني',
      'سعود المالكي',
      'فهد العتيبي',
      'تركي العنزي',
      'هند البقمي',
      'ريان البلوي',
      'بندر الجهني',
      'ريم الخالدي',
      'خالد الغامدي',
      'سعد العسيري',
      'مشاري الحازمي',
      'إبراهيم الصالح',
      'أحمد الغامدي',
      'طارق العمري',
      'وليد الرويلي',
      'يوسف الثبيتي',
      'سارة الشمري',
      'ماجد القرني',
      'هيثم الفيفي',
      'خالد السعدي',
      'نايف الهذلي',
      'عادل السلمي',
      'راشد الجابري',
      'عبدالعزيز الفضلي',
      'منصور الشريف',
      'زياد الخثعمي',
      'حمزة النعمي',
      'حسام باوزير',
      'فهد البارقي',
      'عمر الدوسري',
      'سلمان العريفي',
      'عبدالرحمن الشهوان',
      'عصام الغامدي',
      'باسم العمودي',
      'مهند الكناني',
      'سعود الدوسري',
      'طلال الصبحي',
      'نايف القحطاني',
      'عبدالملك الحربي',
      'سالم الدوسري',
    ];
    const sampleNamesEn = [
      'Mohammed Al-Qahtani',
      'Abdullah Al-Shehri',
      'Sultan Al-Harbi',
      'Faisal Al-Mutairi',
      'Noura Al-Subaie',
      'Mona Al-Zahrani',
      'Saud Al-Malki',
      'Fahad Al-Otaibi',
      'Turki Al-Enazi',
      'Hind Al-Baqami',
      'Rayan Al-Balawi',
      'Bandar Al-Juhani',
      'Reem Al-Khaldi',
      'Khalid Al-Ghamdi',
      'Saad Al-Asiri',
      'Meshari Al-Hazmi',
      'Ibrahim Al-Saleh',
      'Ahmed Al-Ghamdi',
      'Tariq Al-Amri',
      'Waleed Al-Ruwaili',
      'Yousef Al-Thubaiti',
      'Sarah Al-Shammari',
      'Majed Al-Qarni',
      'Haitham Al-Faifi',
      'Khaled Al-Saadi',
      'Naif Al-Hadhli',
      'Adel Al-Sulami',
      'Rashed Al-Jabri',
      'Abdulaziz Al-Fadhli',
      'Mansour Al-Sharif',
      'Ziyad Al-Khathami',
      'Hamzah Al-Naami',
      'Hussam Bawazir',
      'Fahad Al-Bariqi',
      'Omar Al-Dossary',
      'Salman Al-Arefe',
      'Abdulrahman Al-Shahwan',
      'Essam Al-Ghamdi',
      'Basem Al-Amoudi',
      'Mohannad Al-Kinani',
      'Saud Al-Dossary',
      'Talal Al-Subhi',
      'Naif Al-Qahtani',
      'Abdulmalik Al-Harbi',
      'Salem Al-Dossary',
    ];

    final List<PassengerModel> passengers = List.generate(45, (idx) {
      final seatNum = idx + 1;
      final seatStr = seatNum.toString();
      final isMissing = missingSeats.contains(seatNum);
      return PassengerModel(
        id: 'p_$seatStr',
        nameAr: sampleNamesAr[idx],
        nameEn: sampleNamesEn[idx],
        seat: seatStr,
        phone: '+966 50 111 ${seatNum.toString().padLeft(4, '0')}',
        isBoarded: !isMissing,
      );
    });

    final now = DateTime.now();
    const breakDuration = 25;
    final breakEnd = now.add(const Duration(minutes: breakDuration));
    final depStr =
        '${breakEnd.hour.toString().padLeft(2, '0')}:${breakEnd.minute.toString().padLeft(2, '0')}';

    return TripModel(
      tripCode: 'TRIP-102',
      routeAr: 'الرياض ← مكة المكرمة',
      routeEn: 'Riyadh → Makkah',
      busId: 'حافلة #204 - الرائد VIP',
      totalSeats: 45,
      currentStopNameAr: 'استراحة القصيم (ساسكو النخيل)',
      currentStopNameEn: 'Al-Qassim SASCO Palms Station',
      nextEta: '4:30 PM',
      departureTime: depStr,
      arrivalTime: '20:30',
      driverNameAr: 'أحمد محمد',
      driverNameEn: 'Ahmed Mohammed',
      driverPhone: '0500000000',
      restaurantsInfoAr: 'مطاعم وجبات سريعة (البيك، كودو)، كافيهات مختصة، وتموينات ساسكو Palm 24 ساعة.',
      restaurantsInfoEn: 'Fast-food restaurants (Al-Baik, Kudu), specialty cafés, and 24/7 SASCO Palm mart.',
      facilitiesInfoAr: 'دورات مياه نظيفة للرجال والنساء، مسجد مكيف، ومصلى نساء.',
      facilitiesInfoEn: 'Clean restrooms for men & women, air-conditioned mosque, and prayer hall.',
      busRulesAr: 'التدخين ممنوع داخل الحافلة، وتتوفر شبكة Wi-Fi مجانية ومنافذ شحن USB عند كل مقعد.',
      busRulesEn: 'No smoking inside the bus; free Wi-Fi and USB charging ports are available at every seat.',
      geminiApiKey: const String.fromEnvironment('GEMINI_API_KEY'),
      breakDurationMinutes: breakDuration,
      breakStartTime: now,
      breakEndTime: breakEnd,
      status: TripStatus.restStopActive,
      passengers: passengers,
      announcements: [
        AnnouncementModel(
          id: 'ann_init',
          titleAr: '☕ بدأت استراحة الطريق ($breakDuration دقيقة)',
          titleEn: '☕ Rest Stop Started ($breakDuration mins)',
          messageAr:
              'توقف في محطة القصيم. موعد المغادرة المحدد عند الساعة $depStr.',
          messageEn:
              'Al-Qassim rest stop. Scheduled departure at $depStr.',
          timestamp: now.subtract(const Duration(minutes: 2)),
          type: AnnouncementType.breakStarted,
        ),
      ],
      currentPassengerId: 'p_14',
    );
  }

  void _startTickerIfNeeded() {
    _tickerTimer?.cancel();
    _tickerTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.status == TripStatus.restStopActive ||
          state.status == TripStatus.urgentBoarding) {
        if (state.breakEndTime != null) {
          final remaining = state.breakEndTime!.difference(DateTime.now());
          if (remaining.isNegative || remaining.inSeconds == 0) {
            if (state.status != TripStatus.urgentBoarding) {
              state = state.copyWith(status: TripStatus.urgentBoarding);
              _triggerTimeUpAlert();
            }
          } else if (remaining.inSeconds <= 120 && remaining.inSeconds > 0) {
            if (!_twoMinInitialAlertSent || remaining.inSeconds % 20 == 0) {
              _twoMinInitialAlertSent = true;
              _triggerTwoMinWarningAlert();
            }
          }
        }
        // Force state notification for UI timer tick
        state = state.copyWith();
      }
    });
  }

  void _triggerTimeUpAlert() {
    final isAr = _isArabic;
    _notificationService.triggerAlert(
      title: AppStrings.get('timesUpTitle', isArabic: isAr),
      message: AppStrings.get('timesUpBody', isArabic: isAr),
      isUrgent: true,
    );
  }

  void _triggerTwoMinWarningAlert() {
    final isAr = _isArabic;
    _notificationService.triggerAlert(
      title: AppStrings.get('twoMinWarningTitle', isArabic: isAr),
      message: AppStrings.get('twoMinWarningBody', isArabic: isAr),
      isUrgent: true,
    );
  }

  /// Validate seat number per Workshop 04 spec:
  /// Required, 1 to 2 numeric digits only, within 1..totalSeats (default 45).
  SeatValidationResult validateSeatInput(String rawSeat, {required bool isArabic}) {
    final trimmed = rawSeat.trim();
    if (trimmed.isEmpty) {
      return SeatValidationResult(
        isValid: false,
        errorMessage: AppStrings.get('seatRequiredError', isArabic: isArabic),
      );
    }

    final digitRegex = RegExp(r'^[0-9]{1,2}$');
    if (!digitRegex.hasMatch(trimmed)) {
      return SeatValidationResult(
        isValid: false,
        errorMessage: AppStrings.get(
          'seatFormatError',
          isArabic: isArabic,
          params: {'max': '${state.totalSeats}'},
        ),
      );
    }

    final numVal = int.tryParse(trimmed);
    if (numVal == null || numVal < 1 || numVal > state.totalSeats) {
      return SeatValidationResult(
        isValid: false,
        errorMessage: AppStrings.get(
          'seatFormatError',
          isArabic: isArabic,
          params: {'max': '${state.totalSeats}'},
        ),
      );
    }

    return SeatValidationResult(
      isValid: true,
      normalizedSeat: numVal.toString(),
    );
  }

  /// Join trip with trip code & seat validation
  SeatValidationResult joinTripAsPassenger({
    required String rawTripCode,
    required String rawSeat,
    required bool isArabic,
  }) {
    final code = rawTripCode.trim();
    if (code.isEmpty ||
        code.toUpperCase() != state.tripCode.trim().toUpperCase()) {
      return SeatValidationResult(
        isValid: false,
        errorMessage: AppStrings.get(
          'invalidCode',
          isArabic: isArabic,
          params: {'code': state.tripCode},
        ),
      );
    }

    final seatValidation = validateSeatInput(rawSeat, isArabic: isArabic);
    if (!seatValidation.isValid) {
      return seatValidation;
    }

    final seatStr = seatValidation.normalizedSeat!;
    final existingIdx = state.passengers.indexWhere((p) => p.seat == seatStr);
    if (existingIdx != -1) {
      state = state.copyWith(currentPassengerId: state.passengers[existingIdx].id);
    } else {
      final newPax = PassengerModel(
        id: 'p_$seatStr',
        nameAr: 'مسافر مقعد $seatStr',
        nameEn: 'Passenger Seat $seatStr',
        seat: seatStr,
        phone: '+966 50 000 ${seatStr.padLeft(4, '0')}',
        isBoarded: false,
      );
      state = state.copyWith(
        passengers: [newPax, ...state.passengers],
        currentPassengerId: newPax.id,
      );
    }

    return SeatValidationResult(isValid: true, normalizedSeat: seatStr);
  }

  /// Start break with duration in minutes
  Future<void> startBreak(int minutes, {required bool isArabic}) async {
    final now = DateTime.now();
    final endTime = now.add(Duration(minutes: minutes));
    final depStr =
        '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';
    _twoMinInitialAlertSent = false;

    final newAnnouncement = AnnouncementModel(
      id: 'ann_${now.millisecondsSinceEpoch}',
      titleAr: '☕ بدأت استراحة الطريق ($minutes دقيقة)',
      titleEn: '☕ Rest Stop Started ($minutes mins)',
      messageAr:
          'يرجى العودة إلى الحافلة وتأكيد حضورك قبل $depStr.',
      messageEn:
          'Please return and confirm your seat before $depStr.',
      timestamp: now,
      type: AnnouncementType.breakStarted,
    );

    state = state.copyWith(
      breakDurationMinutes: minutes,
      breakStartTime: now,
      breakEndTime: endTime,
      departureTime: depStr,
      status: TripStatus.restStopActive,
      announcements: [newAnnouncement, ...state.announcements],
    );

    await _notificationService.triggerAlert(
      title: newAnnouncement.getTitle(isArabic),
      message: newAnnouncement.getMessage(isArabic),
      isUrgent: false,
    );

    await _notificationService.scheduleOfflineAlarms(
      breakEndTime: endTime,
      isArabic: isArabic,
    );
  }

  /// Extend break by given minutes and reschedule offline alarms
  Future<void> extendBreak(int minutes) async {
    if (state.breakEndTime == null) return;
    final newEndTime = state.breakEndTime!.add(Duration(minutes: minutes));
    final depStr =
        '${newEndTime.hour.toString().padLeft(2, '0')}:${newEndTime.minute.toString().padLeft(2, '0')}';
    if (newEndTime.difference(DateTime.now()).inSeconds > 120) {
      _twoMinInitialAlertSent = false;
    }

    state = state.copyWith(
      breakEndTime: newEndTime,
      breakDurationMinutes: state.breakDurationMinutes + minutes,
      departureTime: depStr,
      status: TripStatus.restStopActive,
    );

    await _notificationService.scheduleOfflineAlarms(
      breakEndTime: newEndTime,
      isArabic: _isArabic,
    );
  }

  /// End break immediately
  void endBreak() {
    _twoMinInitialAlertSent = false;
    state = state.copyWith(
      status: TripStatus.cruising,
      clearBreakTimes: true,
    );
    _notificationService.cancelAllScheduledAlarms();
  }

  /// Urgent broadcast to all missing passengers
  Future<void> triggerUrgentBroadcast({required bool isArabic}) async {
    final now = DateTime.now();
    final newAnnouncement = AnnouncementModel(
      id: 'urgent_${now.millisecondsSinceEpoch}',
      titleAr: '🚨 تنبيه عاجل: الحافلة تستعد للتحرك فوراً!',
      titleEn: '🚨 URGENT: Bus is departing immediately!',
      messageAr:
          'يرجى من جميع الركاب المتواجدين خارج الحافلة الصعود فوراً وضغط "صعدت الباص".',
      messageEn:
          'All passengers outside must return immediately and confirm attendance.',
      timestamp: now,
      isUrgent: true,
      type: AnnouncementType.urgentAlert,
    );

    state = state.copyWith(
      status: TripStatus.urgentBoarding,
      announcements: [newAnnouncement, ...state.announcements],
    );

    await _notificationService.triggerAlert(
      title: newAnnouncement.getTitle(isArabic),
      message: newAnnouncement.getMessage(isArabic),
      isUrgent: true,
    );
  }

  /// Toggle passenger attendance (for driver manifest)
  void togglePassengerBoarding(String passengerId) {
    final updatedList = state.passengers.map((p) {
      if (p.id == passengerId) {
        final newBoarded = !p.isBoarded;
        return p.copyWith(
          isBoarded: newBoarded,
          boardedAt: newBoarded ? DateTime.now() : null,
          clearBoardedAt: !newBoarded,
          checkedInByDriver: true,
        );
      }
      return p;
    }).toList();

    state = state.copyWith(passengers: updatedList);
  }

  /// Passenger checks themselves in (Hero CTA)
  void passengerCheckIn(String passengerId) {
    final updatedList = state.passengers.map((p) {
      if (p.id == passengerId) {
        return p.copyWith(
          isBoarded: true,
          boardedAt: DateTime.now(),
          checkedInByDriver: false,
        );
      }
      return p;
    }).toList();

    state = state.copyWith(passengers: updatedList);
  }

  /// Undo check in (for testing / correction)
  void passengerCancelCheckIn(String passengerId) {
    final updatedList = state.passengers.map((p) {
      if (p.id == passengerId) {
        return p.copyWith(
          isBoarded: false,
          clearBoardedAt: true,
        );
      }
      return p;
    }).toList();

    state = state.copyWith(passengers: updatedList);
  }

  /// Save Driver Trip Survey and/or uploaded trip information document
  void updateTripSurveyAndFile({
    required String tripCode,
    required String busId,
    required String routeAr,
    required String routeEn,
    required String driverNameAr,
    required String driverNameEn,
    required String driverPhone,
    required String currentStopNameAr,
    required String currentStopNameEn,
    required String departureTime,
    required String arrivalTime,
    required String nextEta,
    required String restaurantsInfoAr,
    required String restaurantsInfoEn,
    required String facilitiesInfoAr,
    required String facilitiesInfoEn,
    required String busRulesAr,
    required String busRulesEn,
    String? uploadedFileName,
    bool clearUploadedFile = false,
    required String uploadedFileContent,
    required String geminiApiKey,
  }) {
    state = state.copyWith(
      tripCode: tripCode.trim().isEmpty ? state.tripCode : tripCode.trim(),
      busId: busId.trim().isEmpty ? state.busId : busId.trim(),
      routeAr: routeAr.trim().isEmpty ? state.routeAr : routeAr.trim(),
      routeEn: routeEn.trim().isEmpty ? state.routeEn : routeEn.trim(),
      driverNameAr:
          driverNameAr.trim().isEmpty ? state.driverNameAr : driverNameAr.trim(),
      driverNameEn:
          driverNameEn.trim().isEmpty ? state.driverNameEn : driverNameEn.trim(),
      driverPhone:
          driverPhone.trim().isEmpty ? state.driverPhone : driverPhone.trim(),
      currentStopNameAr: currentStopNameAr.trim().isEmpty
          ? state.currentStopNameAr
          : currentStopNameAr.trim(),
      currentStopNameEn: currentStopNameEn.trim().isEmpty
          ? state.currentStopNameEn
          : currentStopNameEn.trim(),
      departureTime:
          departureTime.trim().isEmpty ? state.departureTime : departureTime.trim(),
      arrivalTime:
          arrivalTime.trim().isEmpty ? state.arrivalTime : arrivalTime.trim(),
      nextEta: nextEta.trim().isEmpty ? state.nextEta : nextEta.trim(),
      restaurantsInfoAr: restaurantsInfoAr.trim(),
      restaurantsInfoEn: restaurantsInfoEn.trim(),
      facilitiesInfoAr: facilitiesInfoAr.trim(),
      facilitiesInfoEn: facilitiesInfoEn.trim(),
      busRulesAr: busRulesAr.trim(),
      busRulesEn: busRulesEn.trim(),
      uploadedFileName: uploadedFileName,
      clearUploadedFileName: clearUploadedFile,
      uploadedFileContent: uploadedFileContent.trim(),
      geminiApiKey: geminiApiKey.trim(),
    );
  }

  void toggleOfflineMode() {
    state = state.copyWith(isOfflineMode: !state.isOfflineMode);
  }

  void setOfflineMode(bool offline) {
    state = state.copyWith(isOfflineMode: offline);
  }

  /// Helper for testing/demoing the last-2-minute or 1-second boundary scenario
  void setRemainingBreakSeconds(int seconds) {
    final now = DateTime.now();
    final endTime = now.add(Duration(seconds: seconds));
    _twoMinInitialAlertSent = false;
    state = state.copyWith(
      breakStartTime: now,
      breakEndTime: endTime,
      status: TripStatus.restStopActive,
    );
  }

  void markAllAnnouncementsRead() {
    final updated =
        state.announcements.map((a) => a.copyWith(isRead: true)).toList();
    state = state.copyWith(announcements: updated);
  }

  void switchCurrentPassenger(String passengerId) {
    state = state.copyWith(currentPassengerId: passengerId);
  }

  void resetDemoTrip() {
    _twoMinInitialAlertSent = false;
    state = _generateInitialTrip();
    if (state.breakEndTime != null) {
      _notificationService.scheduleOfflineAlarms(
        breakEndTime: state.breakEndTime!,
        isArabic: _isArabic,
      );
    }
  }

  @override
  void dispose() {
    _tickerTimer?.cancel();
    super.dispose();
  }
}

final tripStateProvider =
    StateNotifierProvider<TripStateNotifier, TripModel>((ref) {
  return TripStateNotifier(ref);
});
