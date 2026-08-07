import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'country_provider.dart';

const _onboardingCompletedKey = 'onboarding_completed';

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._box) : super(_loadSettings(_box));

  final Box<String> _box;

  static AppSettings _loadSettings(Box<String> box) {
    return AppSettings(
      onboardingCompleted: box.get(_onboardingCompletedKey) == 'true',
    );
  }

  void completeOnboarding() {
    _box.put(_onboardingCompletedKey, 'true');
    state = state.copyWith(onboardingCompleted: true);
  }

  void resetOnboarding() {
    _box.delete(_onboardingCompletedKey);
    state = state.copyWith(onboardingCompleted: false);
  }
}

class AppSettings {
  const AppSettings({
    this.onboardingCompleted = false,
  });

  final bool onboardingCompleted;

  AppSettings copyWith({
    bool? onboardingCompleted,
  }) {
    return AppSettings(
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  final box = ref.watch(settingsBoxProvider);
  return SettingsNotifier(box);
});
