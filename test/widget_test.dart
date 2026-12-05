import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tell_me/core/localization/locale_provider.dart';
import 'package:tell_me/core/services/tour_storage_service.dart';
import 'package:tell_me/features/driver/driver_dashboard_screen.dart';
import 'package:tell_me/features/driver/trip_info_survey_screen.dart';
import 'package:tell_me/features/passenger/components/ai_chat_sheet.dart';
import 'package:tell_me/features/passenger/passenger_dashboard_screen.dart';
import 'package:tell_me/main.dart';

void main() {
  testWidgets('First-time guided tour works and onboarding validates empty & valid seat 14',
      (WidgetTester tester) async {
    TourStorageService.resetAll();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const ProviderScope(child: TellMeApp()),
    );
    await tester.pump(const Duration(milliseconds: 400));

    // Guided tour appears automatically on first use
    expect(find.byKey(const Key('tour_next_button')), findsOneWidget);
    expect(find.text('1. بوابة السائق'), findsOneWidget);

    // Step 1 -> Step 2
    await tester.tap(find.byKey(const Key('tour_next_button')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('2. دخول المسافر برقم المقعد'), findsOneWidget);

    // Finish tour ("فهمت ✓")
    await tester.tap(find.byKey(const Key('tour_next_button')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('tour_next_button')), findsNothing);

    // Scenario 3: Empty seat shows required red error
    await tester.ensureVisible(find.byKey(const Key('passenger_join_button')));
    await tester.tap(find.byKey(const Key('passenger_join_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('seat_validation_error')), findsOneWidget);
    expect(find.text('يرجى إدخال رقم المقعد أولاً'), findsOneWidget);

    // Scenario 1: Seat 14 enters Passenger Dashboard
    await tester.enterText(find.byKey(const Key('seat_number_field')), '14');
    await tester.ensureVisible(find.byKey(const Key('passenger_join_button')));
    await tester.tap(find.byKey(const Key('passenger_join_button')));
    await tester.pumpAndSettle();
    expect(find.text('شاشة المسافر'), findsOneWidget);

    // First-time passenger tour also appears automatically
    expect(find.byKey(const Key('tour_skip_button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tour_skip_button')));
    await tester.pump(const Duration(milliseconds: 300));

    // Tap "صعدت الباص" -> transforms into "نزلت من الباص"
    expect(find.text('صعدت الباص'), findsOneWidget);
    await tester.tap(find.text('صعدت الباص'));
    await tester.pumpAndSettle();
    expect(find.text('نزلت من الباص'), findsOneWidget);

    // Tap "نزلت من الباص" -> transforms back into "صعدت الباص"
    await tester.tap(find.byKey(const Key('stepped_off_button')));
    await tester.pumpAndSettle();
    expect(find.text('صعدت الباص'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('All main screens and first-time tours render cleanly without overflow in AR & EN',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    Future<void> verifyScreen(
      ProviderContainer container,
      bool isAr,
      String name,
      Widget widget,
    ) async {
      final errors = <FlutterErrorDetails>[];
      final prevOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        errors.add(details);
      };
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: isAr ? const Locale('ar') : const Locale('en'),
            home: widget,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      FlutterError.onError = prevOnError;
      final ex = tester.takeException();
      expect(errors, isEmpty,
          reason:
              'Layout error on $name (isAr=$isAr): ${errors.map((e) => e.exceptionAsString()).join('\n')}');
      expect(ex, isNull, reason: 'Layout exception on $name (isAr=$isAr): $ex');
    }

    for (final isAr in [true, false]) {
      TourStorageService.resetAll();
      final container = ProviderContainer();
      container.read(isArabicProvider.notifier).setArabic(isAr);

      await verifyScreen(
        container,
        isAr,
        'PassengerDashboardScreen',
        const PassengerDashboardScreen(),
      );
      await verifyScreen(
        container,
        isAr,
        'DriverDashboardScreen',
        const DriverDashboardScreen(),
      );
      await verifyScreen(
        container,
        isAr,
        'TripInfoSurveyScreen',
        const TripInfoSurveyScreen(),
      );
      await verifyScreen(
        container,
        isAr,
        'AiChatSheet',
        const Scaffold(body: AiChatSheet()),
      );

      container.dispose();
    }
  });
}
