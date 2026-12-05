import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'tour_storage_stub.dart'
    if (dart.library.js_interop) 'tour_storage_web.dart';

class TourStorageService {
  static final Map<String, bool> _memorySeen = {};

  static bool hasSeen(String tourId) {
    if (_memorySeen[tourId] == true) return true;
    final stored = hasSeenTourPlatform(tourId);
    if (stored) _memorySeen[tourId] = true;
    return stored;
  }

  static void markSeen(String tourId) {
    _memorySeen[tourId] = true;
    setTourSeenPlatform(tourId, true);
  }

  static void resetAll() {
    _memorySeen.clear();
    resetAllToursPlatform();
  }
}

/// Allows disabling auto-start in isolated unit tests if desired, enabled by default.
final autoTourEnabledProvider = StateProvider<bool>((ref) => true);
