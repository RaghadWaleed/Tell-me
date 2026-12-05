import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'audio_alert_stub.dart' if (dart.library.js_interop) 'audio_alert_web.dart';

class AudioAlertService {
  static final AudioAlertService _instance = AudioAlertService._internal();
  factory AudioAlertService() => _instance;
  AudioAlertService._internal();

  /// Play high-priority alert sound & repeated strong vibration across platforms
  Future<void> playAlertChime({bool isUrgent = false}) async {
    try {
      // 1. Trigger Web Audio chime + navigator.vibrate if on Web
      if (kIsWeb) {
        triggerWebChime(isUrgent);
      }

      // 2. Native platform sound & repeated heavy haptic vibration
      await SystemSound.play(SystemSoundType.alert);
      if (isUrgent) {
        for (int i = 0; i < 4; i++) {
          await HapticFeedback.heavyImpact();
          if (i < 3) {
            await Future.delayed(const Duration(milliseconds: 150));
          }
        }
      } else {
        await HapticFeedback.mediumImpact();
      }
    } catch (e) {
      debugPrint('Audio alert error: $e');
    }
  }
}
