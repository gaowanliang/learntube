import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/legacy.dart'; // Add legacy import back
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/drift.dart' as drift;
import '../database/app_database.dart';

final dictationSettingsProvider =
    StateNotifierProvider<DictationSettingsNotifier, DictationSettingsState>((
      ref,
    ) {
      return DictationSettingsNotifier();
    });

class DictationSettingsState {
  final bool showSubtitleContext;
  final int subtitleTimingOffsetMs;

  DictationSettingsState({
    this.showSubtitleContext = true,
    this.subtitleTimingOffsetMs = 500,
  });

  DictationSettingsState copyWith({
    bool? showSubtitleContext,
    int? subtitleTimingOffsetMs,
  }) {
    return DictationSettingsState(
      showSubtitleContext: showSubtitleContext ?? this.showSubtitleContext,
      subtitleTimingOffsetMs:
          subtitleTimingOffsetMs ?? this.subtitleTimingOffsetMs,
    );
  }
}

class DictationSettingsNotifier extends StateNotifier<DictationSettingsState> {
  DictationSettingsNotifier() : super(DictationSettingsState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final db = AppDatabase();
    try {
      final settingsList = await db.select(db.appSettings).get();
      final settingsMap = {for (var s in settingsList) s.key: s.value};

      bool? showContext;
      if (settingsMap.containsKey('show_subtitle_context')) {
        showContext = settingsMap['show_subtitle_context'] == 'true';
      }

      int? offsetMs;
      if (settingsMap.containsKey('subtitle_timing_offset_ms')) {
        offsetMs = int.tryParse(settingsMap['subtitle_timing_offset_ms']!);
      }

      // Migration from SharedPreferences if DB is empty for these keys
      if (showContext == null || offsetMs == null) {
        final prefs = await SharedPreferences.getInstance();

        if (showContext == null) {
          showContext = prefs.getBool('show_subtitle_context') ?? true;
          // Persist to DB for future
          await _saveSetting('show_subtitle_context', showContext.toString());
        }

        if (offsetMs == null) {
          offsetMs = prefs.getInt('subtitle_timing_offset_ms') ?? 500;
          await _saveSetting('subtitle_timing_offset_ms', offsetMs.toString());
        }
      }

      state = state.copyWith(
        showSubtitleContext: showContext ?? true,
        subtitleTimingOffsetMs: offsetMs ?? 500,
      );
    } catch (e) {
      // Fallback if DB fails
      print('Error loading settings from DB: $e');
      final prefs = await SharedPreferences.getInstance();
      final showContext = prefs.getBool('show_subtitle_context') ?? true;
      final offsetMs = prefs.getInt('subtitle_timing_offset_ms') ?? 500;
      state = state.copyWith(
        showSubtitleContext: showContext,
        subtitleTimingOffsetMs: offsetMs,
      );
    }
  }

  Future<void> _saveSetting(String key, String value) async {
    final db = AppDatabase();
    await db
        .into(db.appSettings)
        .insertOnConflictUpdate(
          AppSetting(key: key, value: value, type: 'string'),
        );
  }

  Future<void> toggleSubtitleContext(bool value) async {
    await _saveSetting('show_subtitle_context', value.toString());

    // Also update prefs for backup/compatibility if desired, or just drop it.
    // Keeping prefs in sync might be safer during transition.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('show_subtitle_context', value);

    state = state.copyWith(showSubtitleContext: value);
  }

  Future<void> setSubtitleTimingOffset(int value) async {
    await _saveSetting('subtitle_timing_offset_ms', value.toString());

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('subtitle_timing_offset_ms', value);

    state = state.copyWith(subtitleTimingOffsetMs: value);
  }
}
