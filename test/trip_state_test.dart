import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tell_me/core/services/gemini_ai_service.dart';
import 'package:tell_me/features/models/trip_model.dart';
import 'package:tell_me/features/providers/trip_state_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TripStateNotifier & Workshop 04 Specification Tests', () {
    test('Initial trip state matches Workshop 04 45-seat bus with TRIP-102', () {
      final container = ProviderContainer();
      final trip = container.read(tripStateProvider);

      expect(trip.tripCode, 'TRIP-102');
      expect(trip.totalSeats, 45);
      expect(trip.boardedCount, 40);
      expect(trip.missingCount, 5);
      expect(trip.currentPassenger?.seat, '14');
      expect(trip.currentPassenger?.isBoarded, false);
      expect(trip.driverPhone, '0500000000');
      container.dispose();
    });

    test('Scenario 1 (Normal): Seat 14 check-in updates manifest in real-time', () {
      final container = ProviderContainer();
      final notifier = container.read(tripStateProvider.notifier);

      final joinRes = notifier.joinTripAsPassenger(
        rawTripCode: 'TRIP-102',
        rawSeat: '14',
        isArabic: true,
      );
      expect(joinRes.isValid, true);
      expect(joinRes.normalizedSeat, '14');

      notifier.passengerCheckIn('p_14');
      final updated = container.read(tripStateProvider);
      expect(updated.boardedCount, 41);
      expect(updated.missingCount, 4);
      expect(updated.currentPassenger?.isBoarded, true);

      notifier.passengerCancelCheckIn('p_14');
      final reverted = container.read(tripStateProvider);
      expect(reverted.boardedCount, 40);
      expect(reverted.currentPassenger?.isBoarded, false);
      expect(reverted.currentPassenger?.boardedAt, isNull);
      container.dispose();
    });

    test('Scenario 2 (Boundary): Seat 45 (last seat) accepted 1 sec before break ends', () {
      final container = ProviderContainer();
      final notifier = container.read(tripStateProvider.notifier);

      notifier.setRemainingBreakSeconds(1);
      final joinRes = notifier.joinTripAsPassenger(
        rawTripCode: 'TRIP-102',
        rawSeat: '45',
        isArabic: true,
      );
      expect(joinRes.isValid, true);
      expect(joinRes.normalizedSeat, '45');

      notifier.passengerCheckIn('p_45');
      final trip = container.read(tripStateProvider);
      expect(trip.currentPassenger?.seat, '45');
      expect(trip.currentPassenger?.isBoarded, true);
      expect(trip.isTimerUrgent, true);
      container.dispose();
    });

    test('Scenario 3 (Failure): Empty or invalid seat returns required error', () {
      final container = ProviderContainer();
      final notifier = container.read(tripStateProvider.notifier);

      final emptyRes = notifier.joinTripAsPassenger(
        rawTripCode: 'TRIP-102',
        rawSeat: '',
        isArabic: true,
      );
      expect(emptyRes.isValid, false);
      expect(emptyRes.errorMessage, 'يرجى إدخال رقم المقعد أولاً');

      final outOfRangeRes = notifier.joinTripAsPassenger(
        rawTripCode: 'TRIP-102',
        rawSeat: '99',
        isArabic: true,
      );
      expect(outOfRangeRes.isValid, false);

      final lettersRes = notifier.joinTripAsPassenger(
        rawTripCode: 'TRIP-102',
        rawSeat: 'ab',
        isArabic: true,
      );
      expect(lettersRes.isValid, false);
      container.dispose();
    });

    test('Ending break clears breakEndTime and sets status cruising', () async {
      final container = ProviderContainer();
      final notifier = container.read(tripStateProvider.notifier);

      await notifier.startBreak(30, isArabic: true);
      expect(container.read(tripStateProvider).status, TripStatus.restStopActive);
      expect(container.read(tripStateProvider).breakEndTime, isNotNull);

      notifier.endBreak();
      final ended = container.read(tripStateProvider);
      expect(ended.status, TripStatus.cruising);
      expect(ended.breakEndTime, isNull);
      expect(ended.breakStartTime, isNull);
      container.dispose();
    });

    test('AI is strictly locked to uploaded file/survey and redirects to driver phone if missing', () async {
      final container = ProviderContainer();
      final notifier = container.read(tripStateProvider.notifier);
      final ai = GeminiAiService();

      notifier.updateTripSurveyAndFile(
        tripCode: 'TRIP-102',
        busId: 'حافلة #204',
        routeAr: 'الرياض ← مكة المكرمة',
        routeEn: 'Riyadh → Makkah',
        driverNameAr: 'أحمد محمد',
        driverNameEn: 'Ahmed Mohammed',
        driverPhone: '0551234567',
        currentStopNameAr: 'محطة القصيم',
        currentStopNameEn: 'Al-Qassim Station',
        departureTime: '15:00',
        arrivalTime: '20:30',
        nextEta: '4:30 PM',
        restaurantsInfoAr: 'مطعم البيك وكافيه ستاربكس',
        restaurantsInfoEn: 'Al-Baik and Starbucks',
        facilitiesInfoAr: 'مسجد ودورات مياه',
        facilitiesInfoEn: 'Mosque and restrooms',
        busRulesAr: 'ممنوع التدخين',
        busRulesEn: 'No smoking',
        uploadedFileName: 'trip_guide.txt',
        uploadedFileContent: 'بوابة المغادرة في المحطة هي البوابة رقم 3.\nكلمة مرور الواي فاي في الحافلة: TellMe2026',
        geminiApiKey: '',
      );

      final trip = container.read(tripStateProvider);

      final fileReply = await ai.answerQuery(
        query: 'ما هي بوابة المغادرة؟',
        trip: trip,
        isArabic: true,
      );
      expect(fileReply.text.contains('\n'), false);
      expect(fileReply.text.contains('البوابة رقم 3'), true);

      final unknownReply = await ai.answerQuery(
        query: 'هل يوجد صيدلية أو كم درجة الحرارة في جدة؟',
        trip: trip,
        isArabic: true,
      );
      expect(unknownReply.text.contains('\n'), false);
      expect(unknownReply.isFallbackToDriver, true);
      expect(unknownReply.text.contains('0551234567'), true);

      final unknownEn = await ai.answerQuery(
        query: 'Is there a hospital nearby?',
        trip: trip,
        isArabic: false,
      );
      expect(unknownEn.text.contains('\n'), false);
      expect(unknownEn.isFallbackToDriver, true);
      expect(unknownEn.text.contains('0551234567'), true);

      container.dispose();
    });
  });
}
