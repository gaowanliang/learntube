import 'package:hooks_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

final dictationSettingsProvider =
    StateNotifierProvider<DictationSettingsNotifier, DictationSettingsState>((
      ref,
    ) {
      return DictationSettingsNotifier();
    });

class DictationSettingsState {
  final bool showSubtitleContext;

  DictationSettingsState({this.showSubtitleContext = true});

  DictationSettingsState copyWith({bool? showSubtitleContext}) {
    return DictationSettingsState(
      showSubtitleContext: showSubtitleContext ?? this.showSubtitleContext,
    );
  }
}

class DictationSettingsNotifier extends StateNotifier<DictationSettingsState> {
  DictationSettingsNotifier() : super(DictationSettingsState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final showContext = prefs.getBool('show_subtitle_context') ?? true;
    state = state.copyWith(showSubtitleContext: showContext);
  }

  Future<void> toggleSubtitleContext(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('show_subtitle_context', value);
    state = state.copyWith(showSubtitleContext: value);
  }
}
