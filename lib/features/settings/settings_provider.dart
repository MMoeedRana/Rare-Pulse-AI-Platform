import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in bootstrap with the loaded instance.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('SharedPreferences not initialised'),
);

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.onboardingDone = false,
  });
  final ThemeMode themeMode;
  final bool onboardingDone;

  AppSettings copyWith({ThemeMode? themeMode, bool? onboardingDone}) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        onboardingDone: onboardingDone ?? this.onboardingDone,
      );
}

class SettingsController extends Notifier<AppSettings> {
  static const _themeKey = 'theme_mode';
  static const _onboardKey = 'onboarding_done';

  @override
  AppSettings build() {
    final p = ref.watch(sharedPrefsProvider);
    final theme = ThemeMode.values.firstWhere(
      (m) => m.name == p.getString(_themeKey),
      orElse: () => ThemeMode.system,
    );
    return AppSettings(
      themeMode: theme,
      onboardingDone: p.getBool(_onboardKey) ?? false,
    );
  }

  Future<void> setTheme(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await ref.read(sharedPrefsProvider).setString(_themeKey, mode.name);
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingDone: true);
    await ref.read(sharedPrefsProvider).setBool(_onboardKey, true);
  }

  Future<void> reset() async {
    final p = ref.read(sharedPrefsProvider);
    await p.remove(_themeKey);
    await p.remove(_onboardKey);
    state = const AppSettings();
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);
