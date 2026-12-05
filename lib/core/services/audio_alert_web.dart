import 'dart:js_interop';

@JS('playTellMeChime')
external void _jsPlayChime(JSBoolean isUrgent);

void triggerWebChime(bool isUrgent) {
  try {
    _jsPlayChime(isUrgent.toJS);
  } catch (_) {}
}
