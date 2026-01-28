import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/theme/theme.dart';

// State class to hold both theme mode and color seed
class ThemeState {
  final ThemeMode themeMode;
  final ColorSeed colorSeed;

  const ThemeState({
    required this.themeMode,
    required this.colorSeed,
  });

  ThemeState copyWith({
    ThemeMode? themeMode,
    ColorSeed? colorSeed,
  }) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      colorSeed: colorSeed ?? this.colorSeed,
    );
  }
}

class ThemeNotifier extends StateNotifier<ThemeState> {
  ThemeNotifier()
      : super(const ThemeState(
            themeMode: ThemeMode.system, colorSeed: ColorSeed.baseColor)) {
    _loadSettings();
  }

  static const _themeModeKey = 'theme_mode';
  static const _colorSeedKey = 'color_seed';

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final themeModeIndex = prefs.getInt(_themeModeKey);
    final colorSeedLabel = prefs.getString(_colorSeedKey);

    ThemeMode mode = ThemeMode.system;
    if (themeModeIndex != null) {
      mode = ThemeMode.values[themeModeIndex];
    }

    ColorSeed seed = ColorSeed.baseColor;
    if (colorSeedLabel != null) {
      try {
        seed = ColorSeed.values
            .firstWhere((e) => e.label == colorSeedLabel);
      } catch (_) {}
    }

    state = ThemeState(themeMode: mode, colorSeed: seed);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeModeKey, mode.index);
  }

  Future<void> setColorSeed(ColorSeed seed) async {
    state = state.copyWith(colorSeed: seed);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_colorSeedKey, seed.label);
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeState>((ref) {
  return ThemeNotifier();
});
