import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/shared_preferences_provider.dart';

part 'theme_provider.g.dart';

const _themeModeKey = 'notice_101_theme_mode';

/// Manages the application's [ThemeMode] with persistence in [SharedPreferences].
@Riverpod(keepAlive: true)
class AppThemeMode extends _$AppThemeMode {
  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getString(_themeModeKey);
    return switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  /// Toggles between light and dark themes.
  Future<void> toggle(Brightness currentBrightness) async {
    final next = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    state = next;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_themeModeKey, next.name);
  }
}
