import 'dart:async';
import 'package:flutter/material.dart';
import 'package:drift/drift.dart' hide Column, View; // Import Drift
import 'package:media_kit/media_kit.dart' as mk; // Alias MediaKit
import 'package:media_kit_video/media_kit_video.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../core/provider/dictation_settings_provider.dart';
import '../../../services/cache_service.dart';
import '../../../services/vocabulary_service.dart';
import '../../../services/ai_service.dart'; // Import AI Service
import 'widgets/video_player_section.dart';
import 'widgets/dictation_input_field.dart';
import 'widgets/sentence_word_selector.dart';
import 'widgets/control_panel.dart';
import 'widgets/feedback_card.dart';
import 'widgets/translation_sheet.dart';
import 'widgets/ai_analysis_sheet.dart'; // Import
import 'widgets/subtitle_context_list.dart';
import '../../../services/media_service.dart';
import '../../../core/database/app_database.dart'; // Drift DB definitions (Media class)
import '../../../core/utils/responsive.dart';
import 'models/subtitle_entry.dart';
import 'widgets/dictation_mode_selector.dart';
import 'widgets/cloze_hint_card.dart';
import 'widgets/ai_feedback_card.dart';
import 'widgets/dictation_progress.dart';
import 'translation_practice_screen.dart';
import '../../../app_config.local.dart';

enum FeedbackType { none, info, dictating, success, error }

class DictationScreen extends ConsumerStatefulWidget {
  const DictationScreen({super.key});

  @override
  ConsumerState<DictationScreen> createState() => _DictationScreenState();
}

class _DictationScreenState extends ConsumerState<DictationScreen>
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {
  late final mk.Player player;
  late final VideoController controller;
  final TextEditingController dictationController = TextEditingController();

  List<SubtitleEntry> subtitles = [];
  int currentSubtitleIndex = 0;

  // State Machine
  DictationState dictationState = DictationState.playing;

  String feedbackMessage = '';
  FeedbackType feedbackType = FeedbackType.none;
  Timer? positionTimer;
  StreamSubscription? _segmentPlaySubscription;

  bool isKeyboardVisible = false;
  bool isLoading = true;
  bool firstRun = true;
  String videoUrl = '';
  String srtUrl = '';

  // AI Modes State
  bool _isAiClozeMode = false;
  String? _currentClozeHint;
  String _aiFeedback = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    MediaService().currentMedia.addListener(_onMediaChanged);

    player = mk.Player();
    controller = VideoController(player);

    _initMedia();
  }

  void _initMedia() async {
    // Try restore last session
    await MediaService().restoreLastMedia();

    final currentMedia = MediaService().currentMedia.value;
    if (currentMedia != null) {
      if (mounted) {
        setState(() {
          videoUrl = currentMedia.videoUrl;
          srtUrl = currentMedia.subtitleUrl;
        });
        _initializeApp();
      }
    } else {
      // Only fallback if really nothing found
      if (mounted) {
        setState(() {
          videoUrl = AppConfig.defaultVideoUrl;
          srtUrl = AppConfig.defaultSubtitleUrl;
        });
        _initializeApp();
      }
    }
  }

  void _onMediaChanged() {
    final newMedia = MediaService().currentMedia.value;
    if (newMedia != null && newMedia.videoUrl != videoUrl) {
      if (mounted) {
        setState(() {
          videoUrl = newMedia.videoUrl;
          srtUrl = newMedia.subtitleUrl;
          // Reset state
          subtitles = [];
          currentSubtitleIndex = 0;
          dictationState = DictationState.playing;
          isLoading = true;
        });
        _initializeApp();
      }
    }
  }

  void _initializeApp() async {
    await _loadCachedContent();
    await _loadProgress();
    await _initializePlayer();
  }

  Future<void> _loadCachedContent() async {
    try {
      setState(() {
        isLoading = true;
        feedbackMessage = '正在加载缓存内容...';
      });

      // 尝试获取缓存的字幕
      debugPrint('Attempting to load SRT from: $srtUrl');
      String? cachedSrtContent = await CacheService.getCachedSrtContent(srtUrl);
      debugPrint('Cache hit: ${cachedSrtContent != null}, Length: ${cachedSrtContent?.length}');

      if (cachedSrtContent != null) {
        subtitles = _parseSrt(cachedSrtContent);
        debugPrint('Loaded ${subtitles.length} subtitles from cache');
      } else {
        // 下载并缓存字幕
        setState(() {
          feedbackMessage = '正在下载字幕文件...';
        });
        debugPrint('Downloading SRT...');
        cachedSrtContent = await CacheService.cacheSrt(srtUrl);
        if (cachedSrtContent != null) {
          subtitles = _parseSrt(cachedSrtContent);
          debugPrint('Loaded ${subtitles.length} subtitles from download');
        } else {
             debugPrint('Failed to download/cache SRT');
        }
      }

      // 尝试获取缓存的视频
      String? cachedVideoPath = await CacheService.getCachedVideoPath(videoUrl);

      if (cachedVideoPath == null) {
        // 在后台缓存视频
        setState(() {
          feedbackMessage = '正在缓存视频文件...';
        });
        CacheService.cacheVideo(videoUrl);
      }

      setState(() {
        isLoading = false;
        feedbackMessage = '';
      });
    } catch (e) {
      print('Error loading cached content: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _loadProgress() async {
    final progress = await CacheService.getProgress();
    debugPrint('Loaded progress: $progress');
    if (progress != null && subtitles.isNotEmpty) {
      final savedIndex = progress['currentIndex'] ?? 0;
      final savedTotal = progress['totalCount'] ?? 0;
      debugPrint(
        '⭐⭐⭐ Restoring progress: $savedIndex of $savedTotal subtitles',
      );

      // 验证进度是否有效
      if (savedTotal == subtitles.length && savedIndex < subtitles.length) {
        setState(() {
          currentSubtitleIndex = savedIndex;
          feedbackMessage = '已恢复上次进度';
          feedbackType = FeedbackType.info;
        });
      }
    }
  }

  Future<void> _initializePlayer() async {
    // 尝试使用缓存的视频文件
    String? cachedVideoPath = await CacheService.getCachedVideoPath(videoUrl);
    final mediaSource = cachedVideoPath ?? videoUrl;

    await player.open(mk.Media(mediaSource));

    // 监听播放位置
    positionTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (mounted && dictationState == DictationState.playing) {
        _checkSubtitleTiming();
      }
    });
  }

  List<SubtitleEntry> _parseSrt(String srtContent) {
    debugPrint('Parsing Subtitle content...');
    final List<SubtitleEntry> entries = [];
    
    if (srtContent.isEmpty) return entries;

    // 移除 BOM
    String content = srtContent;
    if (content.codeUnitAt(0) == 65279) {
      content = content.substring(1);
    }

    // 统一处理不同的换行符格式
    final normalizedContent = content
        .replaceAll('\r\n', '\n') // Windows格式
        .replaceAll('\r', '\n'); // Mac格式

    final blocks = normalizedContent.split('\n\n');
    debugPrint('Found ${blocks.length} blocks');

    int indexCounter = 1;

    for (final block in blocks) {
      final lines = block.trim().split('\n');
      if (lines.isEmpty) continue;
      
      // Skip WEBVTT header or metadata blocks
      if (lines[0].trim().toUpperCase() == 'WEBVTT' || lines[0].startsWith('Kind:') || lines[0].startsWith('Language:')) {
          continue;
      }

      String timeLine = '';
      String text = '';
      int? index;
      
      // Regex for timestamp line (00:00:00.000 --> 00:00:00.000)
      // Supports . and , for milliseconds
      final timeRegex = RegExp(r'(\d{2}):(\d{2}):(\d{2})[,.](\d{3})\s*-->\s*(\d{2}):(\d{2}):(\d{2})[,.](\d{3})');

      if (timeRegex.hasMatch(lines[0])) {
          // Case: Time \n Text (VTT without index)
          timeLine = lines[0];
          text = lines.sublist(1).join('\n').trim();
          index = indexCounter++;
      } else if (lines.length >= 2 && timeRegex.hasMatch(lines[1])) {
          // Case: Index \n Time \n Text (SRT Standard)
          index = int.tryParse(lines[0].trim()) ?? indexCounter++;
          timeLine = lines[1];
          text = lines.sublist(2).join('\n').trim();
      } else {
          // Fallback search for timeline
           bool found = false;
          for(int i=0; i<lines.length; i++) {
              if (timeRegex.hasMatch(lines[i])) {
                  timeLine = lines[i];
                  text = lines.sublist(i+1).join('\n').trim();
                  index = indexCounter++;
                  found = true;
                  break;
              }
          }
          if (!found) {
            debugPrint('Skipping non-subtitle block start with: ${lines[0]}');
            continue;
          }
      }

      final timeMatch = timeRegex.firstMatch(timeLine);
      
      if (timeMatch != null) {
          final startTime = Duration(
            hours: int.parse(timeMatch.group(1)!),
            minutes: int.parse(timeMatch.group(2)!),
            seconds: int.parse(timeMatch.group(3)!),
            milliseconds: int.parse(timeMatch.group(4)!),
          );
          final endTime = Duration(
            hours: int.parse(timeMatch.group(5)!),
            minutes: int.parse(timeMatch.group(6)!),
            seconds: int.parse(timeMatch.group(7)!),
            milliseconds: int.parse(timeMatch.group(8)!),
          );

          entries.add(
            SubtitleEntry(
              index: index ?? 0,
              startTime: startTime,
              endTime: endTime,
              text: text,
            ),
          );
        } else {
             debugPrint('Failed to parse timeline match locally: $timeLine');
        }
    }
    debugPrint('Parsed ${entries.length} valid entries');
    return entries;
  }

  void _checkSubtitleTiming() async {
    if (!mounted) return;
    if (subtitles.isEmpty || currentSubtitleIndex >= subtitles.length) return;

    try {
      final position = await player.stream.position.first;
      if (!mounted) return;

      final currentSubtitle = subtitles[currentSubtitleIndex];

      if (firstRun && currentSubtitleIndex != 0) {
        await player.pause();
        debugPrint('Paused player on first run');
        final bufferedStartTime = Duration(
          milliseconds: (currentSubtitle.startTime.inMilliseconds - 500).clamp(
            0,
            currentSubtitle.startTime.inMilliseconds,
          ),
        );
        await player.seek(bufferedStartTime);
        await player.play();

        firstRun = false;
        if (!mounted) return;
      }

      // 增加500毫秒缓冲时间
      final bufferedEndTime =
          currentSubtitle.endTime + const Duration(milliseconds: 500);

      if (position >= bufferedEndTime) {
        // Pause video and enter waiting state
        await player.pause();
        if (!mounted) return;
        setState(() {
          dictationState = DictationState.waiting;
          feedbackMessage = '已暂停，点击按钮开始听写';
          feedbackType = FeedbackType.info;
        });
      }
    } catch (e) {
      debugPrint('Error in _checkSubtitleTiming: $e');
    }
  }

  Future<void> _fetchClozeHint() async {
    if (!_isAiClozeMode || subtitles.isEmpty) return;

    setState(() {
      _currentClozeHint = 'AI 正在生成挖空提示...';
    });

    final currentText = subtitles[currentSubtitleIndex].text;
    String fullHint = '';
    try {
      final stream = AIService().generateClozeStream(currentText);
      await for (final chunk in stream) {
        if (!mounted) return;
        fullHint += chunk;
        setState(() {
          _currentClozeHint = fullHint;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _currentClozeHint = 'AI 提示生成失败: $e');
    }
  }

  void _startDictationMode() {
    // Start dictation - replay audio maybe? Or just focus input.
    // User requirement: "Cover sentence or click button below to dictate"
    // Assuming this moves to 'Dictating' state where input is available.

    // Let's also replay the audio for convenience when starting dictation
    _replayCurrentSubtitleForDictation();

    setState(() {
      dictationState = DictationState.dictating;
      feedbackMessage = _isAiClozeMode ? '请填空听写 (点击刷新图标可重新挖空)' : '正在听写...';
      feedbackType = FeedbackType.dictating;
      _aiFeedback = ''; // Clear old feedback
    });

    // Only fetch if empty or user explicitly requests (we'll handle explicit request via UI button)
    // But on start, if it is cloze mode and empty, fetch it.
    if (_isAiClozeMode &&
        (_currentClozeHint == null || _currentClozeHint!.startsWith('AI'))) {
      _fetchClozeHint();
    }
  }

  void _checkDictation() async {
    if (subtitles.isEmpty || currentSubtitleIndex >= subtitles.length) return;

    final currentSubtitle = subtitles[currentSubtitleIndex];
    final userInput = _normalizeText(dictationController.text);
    final correctText = _normalizeText(currentSubtitle.text);

    if (userInput.isEmpty) {
      setState(() {
        feedbackMessage = '内容不能为空';
        feedbackType = FeedbackType.error;
      });
      return;
    }

    final similarity = _calculateSimilarity(userInput, correctText);

    // In AI Eval mode, we might want to tolerate lower similarity if AI approves,
    // but for now let's keep the hard check and use AI for feedback on failure
    // or nuance on success.
    bool isCorrect = similarity > 0.90;

    if (isCorrect) {
      // Slightly more lenient
      EasyLoading.showToast(
        '正确！',
        duration: const Duration(milliseconds: 1500),
        maskType: EasyLoadingMaskType.none,
        toastPosition: EasyLoadingToastPosition.top,
      );

      setState(() {
        dictationState = DictationState.reviewing;
        feedbackMessage = '回答正确！点击单词加入生词本';
        feedbackType = FeedbackType.success;
        // _aiFeedback = '完美！'; // Don't auto-feedback, let user ask if they want
      });

      // Save progress
      _saveProgress();
    } else {
      setState(() {
        feedbackMessage = '不太准确，可以点击"AI评价"获取分析';
        feedbackType = FeedbackType.error;
      });

      // No auto trigger anymore, user clicks button
    }
  }

  Future<void> _triggerAiEvaluation() async {
    setState(() {
      _aiFeedback = 'AI 思考中...';
    });

    final original = subtitles[currentSubtitleIndex].text;
    final user = dictationController.text;

    String fullFeedback = '';
    try {
      final stream = AIService().evaluateDictationStream(original, user);
      await for (final chunk in stream) {
        if (!mounted) return;
        fullFeedback += chunk;
        setState(() {
          _aiFeedback = fullFeedback;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _aiFeedback = 'AI 分析失败');
    }
  }

  void _showAnswer() {
    setState(() {
      dictationState = DictationState.reviewing;
      feedbackMessage = '点击单词可以加入生词本';
      feedbackType = FeedbackType.info;
    });
  }

  Future<void> _addWordToVocabulary(String word) async {
    // 移除标点符号 (保留字母、数字、汉字、连字符和空格)
    final cleanedWord = word.replaceAll(RegExp(r'[^\w\u4e00-\u9fa5\-\s]'), '');

    if (cleanedWord.trim().isEmpty) return;

    String? currentContext;
    int? timestampMs;
    int? durationMs;

    if (subtitles.isNotEmpty && currentSubtitleIndex < subtitles.length) {
      currentContext = subtitles[currentSubtitleIndex].text;
      timestampMs = subtitles[currentSubtitleIndex].startTime.inMilliseconds;
      durationMs = subtitles[currentSubtitleIndex].duration.inMilliseconds;
    }

    final currentMedia = MediaService().currentMedia.value;
    String? sourceTitle = currentMedia?.title;
    int? mediaId = currentMedia?.id;

    await VocabularyService().addTerm(
      cleanedWord,
      sentence: currentContext,
      sourceVideoTitle: sourceTitle,
      timestampMs: timestampMs,
      durationMs: durationMs,
      mediaId: mediaId,
    );

    if (mounted) {
      EasyLoading.showToast(
        '已添加: $cleanedWord',
        duration: const Duration(milliseconds: 800),
        maskType: EasyLoadingMaskType.none,
        toastPosition: EasyLoadingToastPosition.center,
      );
    }
  }

  Future<void> _addCurrentSentenceToVocabulary() async {
    if (subtitles.isEmpty || currentSubtitleIndex >= subtitles.length) return;
    final text = subtitles[currentSubtitleIndex].text;
    await _addWordToVocabulary(text);
  }

  Future<SubtitleTranslation?> _getSubtitleTranslation(
    int mediaId,
    int startTimeMs,
  ) async {
    final db = AppDatabase();
    return (db.select(db.subtitleTranslations)..where(
          (t) =>
              t.mediaId.equals(mediaId) & t.subtitleIndex.equals(startTimeMs),
        ))
        .getSingleOrNull();
  }

  Future<Media?> _ensureCurrentMedia() async {
    if (MediaService().currentMedia.value != null) {
      return MediaService().currentMedia.value;
    }

    // Try to find by URL
    if (videoUrl.isNotEmpty) {
      final media = await MediaService().getMediaByUrl(videoUrl);
      if (media != null) {
        MediaService().playMedia(media); // Restore state
        return media;
      }

      // If still not found (e.g. first run default video which isn't in DB yet?
      // check if it's the specific test video and add it?)
      if (videoUrl.contains('db.omoe.asia')) {
        // It's likely the default video
        await MediaService().ensureDefaultMedia();
        final defaultMedia = await MediaService().getMediaByUrl(videoUrl);
        if (defaultMedia != null) {
          MediaService().playMedia(defaultMedia);
          return defaultMedia;
        }
      }

      // Auto-create entry for unknown video?
      // For now, let's create a placeholder if it doesn't exist to allow saving.
      final newId = await MediaService().addMedia(
        title: 'Unknown Video',
        videoUrl: videoUrl,
        subtitleUrl: srtUrl,
      );
      final newMedia = await VocabularyService().getMedia(newId);
      if (newMedia != null) {
        MediaService().playMedia(newMedia);
        return newMedia;
      }
    }
    return null;
  }

  Future<void> _saveSubtitleData({
    required int mediaId,
    required int startTimeMs,
    required String text,
    String? translation,
    String? analysis,
  }) async {
    final db = AppDatabase();
    final exists = await _getSubtitleTranslation(mediaId, startTimeMs);

    if (exists != null) {
      await (db.update(
        db.subtitleTranslations,
      )..where((t) => t.id.equals(exists.id))).write(
        SubtitleTranslationsCompanion(
          translation: Value(translation ?? exists.translation),
          aiAnalysis: Value(analysis ?? exists.aiAnalysis),
        ),
      );
    } else {
      await db
          .into(db.subtitleTranslations)
          .insert(
            SubtitleTranslationsCompanion(
              mediaId: Value(mediaId),
              subtitleIndex: Value(startTimeMs), // Using startTime as index
              originalText: Value(text),
              translation: Value(translation),
              aiAnalysis: Value(analysis),
            ),
          );
    }
  }

  void _showTranslation() async {
    if (subtitles.isEmpty || currentSubtitleIndex >= subtitles.length) {
      EasyLoading.showError('没有可翻译的内容');
      return;
    }

    EasyLoading.show(status: '加载中...');

    try {
      final currentSub = subtitles[currentSubtitleIndex];
      final text = currentSub.text;

      // Ensure media
      final currentMedia = await _ensureCurrentMedia();

      // Safety check for Media
      if (currentMedia == null) {
        EasyLoading.dismiss();
        EasyLoading.showError(
          '未找到媒体信息且无法自动创建，请重试。',
          duration: const Duration(seconds: 3),
        );
        return;
      }

      // Check DB
      final savedData = await _getSubtitleTranslation(
        currentMedia.id,
        currentSub.startTime.inMilliseconds,
      );

      EasyLoading.dismiss();

      if (mounted) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (context) => TranslationSheet(
            text: text,
            initialTranslation: savedData?.translation,
            onSave: (translation) {
              _saveSubtitleData(
                mediaId: currentMedia.id,
                startTimeMs: currentSub.startTime.inMilliseconds,
                text: text,
                translation: translation,
              );
            },
          ),
        );
      }
    } catch (e) {
      EasyLoading.dismiss();
      EasyLoading.showError('加载失败: $e');
    }
  }

  void _showAiAnalysis() async {
    if (subtitles.isEmpty || currentSubtitleIndex >= subtitles.length) return;

    EasyLoading.show(status: '加载中...');

    try {
      final currentSub = subtitles[currentSubtitleIndex];

      // Ensure media
      final currentMedia = await _ensureCurrentMedia();

      // Safety check for Media
      if (currentMedia == null) {
        EasyLoading.dismiss();
        EasyLoading.showError(
          '未找到媒体信息，无法存储学习记录。',
          duration: const Duration(seconds: 3),
        );
        return;
      }

      final savedData = await _getSubtitleTranslation(
        currentMedia.id,
        currentSub.startTime.inMilliseconds,
      );

      EasyLoading.dismiss();

      if (mounted) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (context) => AiAnalysisSheet(
            text: currentSub.text,
            initialAnalysis: savedData?.aiAnalysis,
            onSaveAnalysis: (analysis) {
              _saveSubtitleData(
                mediaId: currentMedia.id,
                startTimeMs: currentSub.startTime.inMilliseconds,
                text: currentSub.text,
                analysis: analysis,
              );
            },
          ),
        );
      }
    } catch (e) {
      EasyLoading.dismiss();
      EasyLoading.showError('加载失败: $e');
    }
  }

  String _normalizeText(String text) {
    return text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s\u4e00-\u9fa5]'), '') // 移除标点符号
        .replaceAll(RegExp(r'\s+'), ' '); // 统一空格
  }

  double _calculateSimilarity(String a, String b) {
    if (a == b) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;

    final longer = a.length > b.length ? a : b;
    final shorter = a.length > b.length ? b : a;

    if (longer.isEmpty) return 1.0;

    return (longer.length - _levenshteinDistance(longer, shorter)) /
        longer.length;
  }

  int _levenshteinDistance(String a, String b) {
    final matrix = List.generate(
      a.length + 1,
      (i) => List.filled(b.length + 1, 0),
    );

    for (int i = 0; i <= a.length; i++) {
      matrix[i][0] = i;
    }
    for (int j = 0; j <= b.length; j++) {
      matrix[0][j] = j;
    }

    for (int i = 1; i <= a.length; i++) {
      for (int j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        matrix[i][j] = [
          matrix[i - 1][j] + 1,
          matrix[i][j - 1] + 1,
          matrix[i - 1][j - 1] + cost,
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    return matrix[a.length][b.length];
  }

  void _playPreviousSubtitle() async {
    if (currentSubtitleIndex <= 0) {
      EasyLoading.showToast('已经是第一句了');
      return;
    }

    setState(() {
      currentSubtitleIndex--;
      dictationState = DictationState.playing;
      feedbackMessage = '';
      _currentClozeHint = null;
      _aiFeedback = '';
      dictationController.clear();
    });

    _saveProgress();
    _segmentPlaySubscription?.cancel();

    final prevSubtitle = subtitles[currentSubtitleIndex];
    _playSegment(prevSubtitle);
  }

  void _playNextSubtitle() async {
    if (currentSubtitleIndex + 1 >= subtitles.length) {
      setState(() {
        feedbackMessage = '恭喜！所有听写已完成';
        feedbackType = FeedbackType.info;
        dictationState = DictationState.waiting; // Or finished state
        _currentClozeHint = null;
        _aiFeedback = '';
      });
      return;
    }

    setState(() {
      currentSubtitleIndex++;
      dictationState = DictationState.playing;
      feedbackMessage = '';
      _currentClozeHint = null;
      _aiFeedback = '';
      dictationController.clear();
    });

    _saveProgress();
    _segmentPlaySubscription?.cancel();

    final nextSubtitle = subtitles[currentSubtitleIndex];
    // 提前500毫秒开始播放
    final bufferedStartTime = Duration(
      milliseconds: (nextSubtitle.startTime.inMilliseconds - 500).clamp(
        0,
        nextSubtitle.startTime.inMilliseconds,
      ),
    );

    if (!mounted) return;
    try {
      await player.seek(bufferedStartTime);
      if (!mounted) return;
      await player.play();
    } catch (e) {
      debugPrint('Error playing next subtitle: $e');
    }
  }

  Future<void> _playSegment(SubtitleEntry subtitle) async {
    _segmentPlaySubscription?.cancel();

    final bufferedStartTime = Duration(
      milliseconds: (subtitle.startTime.inMilliseconds - 500).clamp(
        0,
        subtitle.startTime.inMilliseconds,
      ),
    );
    final bufferedEndTime =
        subtitle.endTime + const Duration(milliseconds: 500);

    if (!mounted) return;
    try {
      await player.seek(bufferedStartTime);
      if (!mounted) return;
      await player.play();

      // If we are not in 'playing' state (which relies on the global timer),
      // we need a manual listener to stop playback at the end of the segment.
      if (dictationState != DictationState.playing) {
        if (!mounted) return;
        _segmentPlaySubscription = player.stream.position.listen((position) {
          if (position >= bufferedEndTime) {
            try {
              player.pause();
            } catch (e) {
              debugPrint('Error pausing player: $e');
            }
            _segmentPlaySubscription?.cancel();
          }
        });
      }
    } catch (e) {
      debugPrint('Error playing segment: $e');
    }
  }

  void _replayCurrentSubtitle() {
    if (subtitles.isEmpty || currentSubtitleIndex >= subtitles.length) return;
    _playSegment(subtitles[currentSubtitleIndex]);
  }

  void _replayCurrentSubtitleForDictation() {
    // Wrapper if needed, or just use _replayCurrentSubtitle if context allows
    _replayCurrentSubtitle();
  }

  void _saveProgress() {
    CacheService.saveProgress(currentSubtitleIndex, subtitles.length);
    final currentMedia = MediaService().currentMedia.value;
    if (currentMedia != null) {
      MediaService().updateProgress(currentMedia.id, currentSubtitleIndex);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    MediaService().currentMedia.removeListener(_onMediaChanged);
    positionTimer?.cancel();
    _segmentPlaySubscription?.cancel();
    player.dispose();
    dictationController.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    final view = View.of(context);
    final bottomInset = view.viewInsets.bottom;
    final newKeyboardVisible = bottomInset > 0;

    if (newKeyboardVisible != isKeyboardVisible) {
      setState(() {
        isKeyboardVisible = newKeyboardVisible;
      });
    }
  }

  @override
  bool get wantKeepAlive => true;

  void _showSubtitleListModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 24),
          child: SubtitleContextList(
            subtitles: subtitles,
            currentIndex: currentSubtitleIndex,
            height: double.infinity,
            onSubtitleSelected: (index) {
              Navigator.pop(context);
              setState(() {
                currentSubtitleIndex = index;
                dictationState = DictationState.playing;
                feedbackMessage = '';
                _currentClozeHint = null;
                _aiFeedback = '';
                dictationController.clear();
              });
              _saveProgress();
              _segmentPlaySubscription?.cancel();
              _playSegment(subtitles[index]);
            },
          ),
        );
      },
    );
  }

  Color _getFeedbackColor() {
    switch (feedbackType) {
      case FeedbackType.success:
        return Colors.green;
      case FeedbackType.error:
        return Theme.of(context).colorScheme.error;
      case FeedbackType.dictating:
        return Theme.of(context).colorScheme.secondary;
      case FeedbackType.info:
        return Theme.of(context).colorScheme.primary;
      case FeedbackType.none:
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (isLoading) {
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final currentText =
        (subtitles.isNotEmpty && currentSubtitleIndex < subtitles.length)
        ? subtitles[currentSubtitleIndex].text
        : '';

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      resizeToAvoidBottomInset: true,
      body: Responsive(
        mobile: _buildMobileLayout(context, currentText),
        tablet: _buildWideLayout(context, currentText),
        desktop: _buildWideLayout(context, currentText),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, String currentText) {
    return Column(
      children: [
        DictationProgress(
          currentIndex: currentSubtitleIndex,
          totalCount: subtitles.length,
        ),
        VideoPlayerSection(
          controller: controller,
          isKeyboardVisible: isKeyboardVisible,
        ),
        Expanded(child: _buildContentSection(context, currentText)),
      ],
    );
  }

  Widget _buildWideLayout(BuildContext context, String currentText) {
    final showSubtitleContext = ref.watch(
      dictationSettingsProvider.select((s) => s.showSubtitleContext),
    );

    return Column(
      children: [
        // Top Progress Bar
        DictationProgress(
          currentIndex: currentSubtitleIndex,
          totalCount: subtitles.length,
        ),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left Column: Video & Transcript
              Expanded(
                flex: 5,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 0),
                      child: Column(
                        children: [
                          const SizedBox(height: 16),
                          // Video Player
                          Container(
                            constraints: BoxConstraints(
                              maxWidth: 1200,
                              // 限制视频高度，留出空间给字幕，避免溢出
                              maxHeight: showSubtitleContext
                                  ? constraints.maxHeight * 0.6
                                  : constraints.maxHeight - 32,
                            ),
                            child: AspectRatio(
                              aspectRatio: 16 / 9,
                              child: VideoPlayerSection(
                                controller: controller,
                                isKeyboardVisible: false,
                                height: null,
                              ),
                            ),
                          ),

                          if (showSubtitleContext && subtitles.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            // Transcript List (Fill remaining space)
                            Expanded(
                              child: Container(
                                constraints: const BoxConstraints(
                                  maxWidth: 800,
                                ),
                                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                                child: SubtitleContextList(
                                  subtitles: subtitles,
                                  currentIndex: currentSubtitleIndex,
                                  height: double.infinity,
                                  onSubtitleSelected: (index) {
                                    setState(() {
                                      currentSubtitleIndex = index;
                                      dictationState = DictationState.playing;
                                      feedbackMessage = '';
                                      _currentClozeHint = null;
                                      _aiFeedback = '';
                                      dictationController.clear();
                                    });
                                    _saveProgress();
                                    _segmentPlaySubscription?.cancel();
                                    _playSegment(subtitles[index]);
                                  },
                                ),
                              ),
                            ),
                          ] else
                            const Spacer(),
                        ],
                      ),
                    );
                  },
                ),
              ),
              // Divider
              Container(
                width: 1,
                color: Theme.of(
                  context,
                ).colorScheme.outlineVariant.withOpacity(0.2),
              ),
              // Right Column: Dictation Content
              Expanded(
                flex: 4,
                child: _buildContentSection(context, currentText, isWide: true),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressSection(BuildContext context) {
    if (isKeyboardVisible) return const SizedBox.shrink();
    return DictationProgress(
      currentIndex: currentSubtitleIndex,
      totalCount: subtitles.length,
    );
  }

  Widget _buildContentSection(
    BuildContext context,
    String currentText, {
    bool isWide = false,
  }) {
    final bool isContentHidden =
        (dictationState == DictationState.waiting ||
        dictationState == DictationState.dictating ||
        dictationState == DictationState.playing);

    final bool isInputEnabled = (dictationState == DictationState.dictating);

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: DictationModeSelector(
                    isAiClozeMode: _isAiClozeMode,
                    onModeChanged: (v) => setState(() => _isAiClozeMode = v),
                  ),
                ),
                if (subtitles.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              TranslationPracticeScreen(subtitles: subtitles),
                        ),
                      );
                    },
                    icon: const Icon(Icons.translate),
                    tooltip: '翻译练习',
                    visualDensity: VisualDensity.compact,
                    style: IconButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
                if (!isWide && subtitles.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _showSubtitleListModal,
                    icon: const Icon(Icons.format_list_bulleted_rounded),
                    tooltip: '字幕列表',
                    visualDensity: VisualDensity.compact,
                    style: IconButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),

            if (_isAiClozeMode && _currentClozeHint != null)
              ClozeHintCard(
                hintText: _currentClozeHint!,
                onRefresh: _fetchClozeHint,
                onFill: () => setState(
                  () => dictationController.text = _currentClozeHint!,
                ),
              ),

            FeedbackCard(message: feedbackMessage, color: _getFeedbackColor()),

            AiFeedbackCard(feedback: _aiFeedback),

            const SizedBox(height: 16),

            SentenceWordSelector(
              text: currentText,
              isHidden: isContentHidden,
              onWordSelected: _addWordToVocabulary,
              onReveal: _showAnswer,
            ),
            const SizedBox(height: 16),
            if (dictationState == DictationState.dictating ||
                dictationState == DictationState.reviewing)
              DictationInputField(
                controller: dictationController,
                isEnabled: isInputEnabled,
                onSubmitted: isInputEnabled ? _checkDictation : null,
              ),

            const SizedBox(height: 12),

            ControlPanel(
              state: dictationState,
              onStartDictation: _startDictationMode,
              onCheckAnswer: _checkDictation,
              onShowAnswer: _showAnswer,
              onNext: _playNextSubtitle,
              onPrevious: _playPreviousSubtitle,
              onReplay: _replayCurrentSubtitleForDictation,
              onTranslate: () => _openTranslateSheet(currentText),
              onAnalyze: _showAiAnalysis,
              onEvaluate: _triggerAiEvaluation,
            ),

            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  void _openTranslateSheet(String text) async {
    String? initialTranslation;
    final media = MediaService().currentMedia.value;

    if (media != null) {
      initialTranslation = await MediaService().getSubtitleTranslation(
        media.id,
        currentSubtitleIndex,
      );
    }

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TranslationSheet(
        text: text,
        initialTranslation: initialTranslation,
        onSave: (translation) {
          if (media != null) {
            MediaService().saveSubtitleTranslation(
              media.id,
              currentSubtitleIndex,
              text,
              translation,
            );
          }
        },
      ),
    );
  }
}
