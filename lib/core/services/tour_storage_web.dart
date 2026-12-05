import 'package:web/web.dart' as web;

const String _prefix = 'tellme_tour_seen_';

bool hasSeenTourPlatform(String tourId) {
  try {
    return web.window.localStorage.getItem('$_prefix$tourId') == 'true';
  } catch (_) {
    return false;
  }
}

void setTourSeenPlatform(String tourId, bool seen) {
  try {
    if (seen) {
      web.window.localStorage.setItem('$_prefix$tourId', 'true');
    } else {
      web.window.localStorage.removeItem('$_prefix$tourId');
    }
  } catch (_) {}
}

void resetAllToursPlatform() {
  try {
    for (final id in ['onboarding', 'passenger', 'driver']) {
      web.window.localStorage.removeItem('$_prefix$id');
    }
  } catch (_) {}
}
