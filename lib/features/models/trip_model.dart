import 'passenger_model.dart';
import 'announcement_model.dart';

enum TripStatus {
  cruising,
  restStopActive,
  urgentBoarding,
  departed,
}

class TripModel {
  final String tripCode;
  final String routeAr;
  final String routeEn;
  final String busId;
  final int totalSeats;
  final String currentStopNameAr;
  final String currentStopNameEn;
  final String nextEta;
  final String departureTime;
  final String arrivalTime;
  final String driverNameAr;
  final String driverNameEn;
  final String driverPhone;
  final String restaurantsInfoAr;
  final String restaurantsInfoEn;
  final String facilitiesInfoAr;
  final String facilitiesInfoEn;
  final String busRulesAr;
  final String busRulesEn;
  final String? uploadedFileName;
  final String uploadedFileContent;
  final String geminiApiKey;
  final bool isOfflineMode;
  final int breakDurationMinutes;
  final DateTime? breakStartTime;
  final DateTime? breakEndTime;
  final TripStatus status;
  final List<PassengerModel> passengers;
  final List<AnnouncementModel> announcements;
  final String currentPassengerId;

  const TripModel({
    required this.tripCode,
    required this.routeAr,
    required this.routeEn,
    required this.busId,
    required this.totalSeats,
    required this.currentStopNameAr,
    required this.currentStopNameEn,
    required this.nextEta,
    required this.departureTime,
    required this.arrivalTime,
    required this.driverNameAr,
    required this.driverNameEn,
    required this.driverPhone,
    required this.restaurantsInfoAr,
    required this.restaurantsInfoEn,
    required this.facilitiesInfoAr,
    required this.facilitiesInfoEn,
    required this.busRulesAr,
    required this.busRulesEn,
    this.uploadedFileName,
    this.uploadedFileContent = '',
    this.geminiApiKey = '',
    this.isOfflineMode = false,
    required this.breakDurationMinutes,
    this.breakStartTime,
    this.breakEndTime,
    required this.status,
    required this.passengers,
    required this.announcements,
    required this.currentPassengerId,
  });

  int get boardedCount => passengers.where((p) => p.isBoarded).length;
  int get missingCount => passengers.where((p) => !p.isBoarded).length;
  double get boardedRatio => totalSeats > 0 ? (boardedCount / totalSeats) : 0.0;

  PassengerModel? get currentPassenger {
    try {
      return passengers.firstWhere((p) => p.id == currentPassengerId);
    } catch (_) {
      return passengers.isNotEmpty ? passengers.first : null;
    }
  }

  int get unreadAnnouncementsCount => announcements.where((a) => !a.isRead).length;

  Duration get remainingDuration {
    if (breakEndTime == null) return Duration.zero;
    final now = DateTime.now();
    final difference = breakEndTime!.difference(now);
    return difference.isNegative ? Duration.zero : difference;
  }

  bool get isTimerUrgent {
    if (status == TripStatus.urgentBoarding) return true;
    if (status == TripStatus.restStopActive && breakEndTime != null) {
      final remMs = remainingDuration.inMilliseconds;
      return remMs <= 120000 && remMs > 0; // Last 2 minutes per Workshop 04 spec
    }
    return false;
  }

  String getDriverName(bool isArabic) => isArabic ? driverNameAr : driverNameEn;

  /// Builds the strict, self-contained knowledge base text from the driver survey
  /// and uploaded trip document. Gemini and local fallback are strictly bound to this.
  String buildKnowledgeBaseContext(bool isArabic) {
    final remMins = remainingDuration.inMinutes;
    final remSecs = remainingDuration.inSeconds % 60;
    final isBreak =
        status == TripStatus.restStopActive || status == TripStatus.urgentBoarding;
    final breakLineAr = isBreak
        ? 'الاستراحة نشطة الآن في $currentStopNameAr، المتبقي $remMins دقيقة و $remSecs ثانية (المدة الكلية $breakDurationMinutes دقيقة).'
        : 'الحافلة على الطريق حالياً، ولا توجد استراحة نشطة الآن.';
    final breakLineEn = isBreak
        ? 'Break active at $currentStopNameEn, remaining $remMins mins $remSecs secs (total $breakDurationMinutes mins).'
        : 'Bus is cruising en route; no active rest stop right now.';

    final buffer = StringBuffer();
    if (isArabic) {
      buffer.writeln('=== بيانات استبيان الرحلة المعتمدة ===');
      buffer.writeln('رقم الرحلة: $tripCode');
      buffer.writeln('الحافلة: $busId (السعة: $totalSeats مقعد)');
      buffer.writeln('خط السير: $routeAr');
      buffer.writeln('اسم السائق: $driverNameAr');
      buffer.writeln('هاتف السائق: $driverPhone');
      buffer.writeln('محطة التوقف/الاستراحة: $currentStopNameAr');
      buffer.writeln('حالة الاستراحة والمؤقت: $breakLineAr');
      buffer.writeln('وقت الانطلاق المجدول: $departureTime');
      buffer.writeln('وقت الوصول المتوقع: $arrivalTime (المحطة القادمة: $nextEta)');
      buffer.writeln('مقعد المسافر الحالي: ${currentPassenger?.seat ?? '-'}');
      buffer.writeln('المطاعم والكافيهات: $restaurantsInfoAr');
      buffer.writeln('الخدمات والمرافق: $facilitiesInfoAr');
      buffer.writeln('تعليمات الحافلة: $busRulesAr');
      if (uploadedFileContent.trim().isNotEmpty) {
        buffer.writeln('=== محتوى ملف معلومات الرحلة المرفوع (${uploadedFileName ?? "ملف الرحلة"}) ===');
        buffer.writeln(uploadedFileContent.trim());
      }
    } else {
      buffer.writeln('=== APPROVED TRIP SURVEY DATA ===');
      buffer.writeln('Trip Code: $tripCode');
      buffer.writeln('Bus: $busId (Capacity: $totalSeats seats)');
      buffer.writeln('Route: $routeEn');
      buffer.writeln('Driver Name: $driverNameEn');
      buffer.writeln('Driver Phone: $driverPhone');
      buffer.writeln('Current Stop/Station: $currentStopNameEn');
      buffer.writeln('Break & Timer Status: $breakLineEn');
      buffer.writeln('Scheduled Departure: $departureTime');
      buffer.writeln('Expected Arrival: $arrivalTime (Next ETA: $nextEta)');
      buffer.writeln('Current Passenger Seat: ${currentPassenger?.seat ?? '-'}');
      buffer.writeln('Restaurants & Cafes: $restaurantsInfoEn');
      buffer.writeln('Station Facilities: $facilitiesInfoEn');
      buffer.writeln('Bus Rules & Wi-Fi: $busRulesEn');
      if (uploadedFileContent.trim().isNotEmpty) {
        buffer.writeln('=== UPLOADED TRIP DOCUMENT (${uploadedFileName ?? "Trip File"}) ===');
        buffer.writeln(uploadedFileContent.trim());
      }
    }
    return buffer.toString();
  }

  TripModel copyWith({
    String? tripCode,
    String? routeAr,
    String? routeEn,
    String? busId,
    int? totalSeats,
    String? currentStopNameAr,
    String? currentStopNameEn,
    String? nextEta,
    String? departureTime,
    String? arrivalTime,
    String? driverNameAr,
    String? driverNameEn,
    String? driverPhone,
    String? restaurantsInfoAr,
    String? restaurantsInfoEn,
    String? facilitiesInfoAr,
    String? facilitiesInfoEn,
    String? busRulesAr,
    String? busRulesEn,
    String? uploadedFileName,
    bool clearUploadedFileName = false,
    String? uploadedFileContent,
    String? geminiApiKey,
    bool? isOfflineMode,
    int? breakDurationMinutes,
    DateTime? breakStartTime,
    DateTime? breakEndTime,
    bool clearBreakTimes = false,
    TripStatus? status,
    List<PassengerModel>? passengers,
    List<AnnouncementModel>? announcements,
    String? currentPassengerId,
  }) {
    return TripModel(
      tripCode: tripCode ?? this.tripCode,
      routeAr: routeAr ?? this.routeAr,
      routeEn: routeEn ?? this.routeEn,
      busId: busId ?? this.busId,
      totalSeats: totalSeats ?? this.totalSeats,
      currentStopNameAr: currentStopNameAr ?? this.currentStopNameAr,
      currentStopNameEn: currentStopNameEn ?? this.currentStopNameEn,
      nextEta: nextEta ?? this.nextEta,
      departureTime: departureTime ?? this.departureTime,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      driverNameAr: driverNameAr ?? this.driverNameAr,
      driverNameEn: driverNameEn ?? this.driverNameEn,
      driverPhone: driverPhone ?? this.driverPhone,
      restaurantsInfoAr: restaurantsInfoAr ?? this.restaurantsInfoAr,
      restaurantsInfoEn: restaurantsInfoEn ?? this.restaurantsInfoEn,
      facilitiesInfoAr: facilitiesInfoAr ?? this.facilitiesInfoAr,
      facilitiesInfoEn: facilitiesInfoEn ?? this.facilitiesInfoEn,
      busRulesAr: busRulesAr ?? this.busRulesAr,
      busRulesEn: busRulesEn ?? this.busRulesEn,
      uploadedFileName: clearUploadedFileName
          ? null
          : (uploadedFileName ?? this.uploadedFileName),
      uploadedFileContent: uploadedFileContent ?? this.uploadedFileContent,
      geminiApiKey: geminiApiKey ?? this.geminiApiKey,
      isOfflineMode: isOfflineMode ?? this.isOfflineMode,
      breakDurationMinutes: breakDurationMinutes ?? this.breakDurationMinutes,
      breakStartTime:
          clearBreakTimes ? null : (breakStartTime ?? this.breakStartTime),
      breakEndTime:
          clearBreakTimes ? null : (breakEndTime ?? this.breakEndTime),
      status: status ?? this.status,
      passengers: passengers ?? this.passengers,
      announcements: announcements ?? this.announcements,
      currentPassengerId: currentPassengerId ?? this.currentPassengerId,
    );
  }
}
