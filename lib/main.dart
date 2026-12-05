import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/localization/locale_provider.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/mobile_frame_wrapper.dart';
import 'features/onboarding/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFFFAF8F5),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize notification and alert service
  await NotificationAlertService().initialize();

  runApp(
    const ProviderScope(
      child: TellMeApp(),
    ),
  );
}

class TellMeApp extends ConsumerWidget {
  const TellMeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = ref.watch(isArabicProvider);

    return MaterialApp(
      title: isArabic ? 'أخبرني' : 'Tell Me',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getTheme(isArabic),
      locale: isArabic ? const Locale('ar') : const Locale('en'),
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return MobileFrameWrapper(child: child ?? const SizedBox());
      },
      home: const OnboardingScreen(),
    );
  }
}
