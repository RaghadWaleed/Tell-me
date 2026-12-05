import 'package:flutter_riverpod/flutter_riverpod.dart';

class IsArabicNotifier extends StateNotifier<bool> {
  IsArabicNotifier() : super(true); // Arabic as default per specification

  void toggle() {
    state = !state;
  }

  void setArabic(bool value) {
    state = value;
  }
}

final isArabicProvider = StateNotifierProvider<IsArabicNotifier, bool>((ref) {
  return IsArabicNotifier();
});
