import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:media_kit/media_kit.dart' as mk;
import 'package:media_kit_video/media_kit_video.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/responsive.dart';
import '../../../services/vocabulary_service.dart';
import '../../../services/ai_service.dart';
import '../../../services/cache_service.dart';

class VocabularyDetailScreen extends StatefulWidget {
  final Vocabulary vocabulary;

  const VocabularyDetailScreen({super.key, required this.vocabulary});

  @override
  State<VocabularyDetailScreen> createState() => _VocabularyDetailScreenState();
}

class _VocabularyDetailScreenState extends State<VocabularyDetailScreen> {
  late final mk.Player player;
  late final VideoController controller;
  bool _playerInitialized = false;
  bool _isAnalyzing = false;
  String? _aiAnalysis;
  String _thinking = '';

  @override
  void initState() {
    super.initState();
    player = mk.Player();
    controller = VideoController(player);
    _initPlayer();

    if (widget.vocabulary.translation == null) {
      _generateDefinition();
    }
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Future<void> _initPlayer() async {
    if (!mounted || widget.vocabulary.mediaId == null) return;

    final media = await VocabularyService().getMedia(widget.vocabulary.mediaId!);
    if (media == null || !mounted) return;

    String? cachedVideoPath = await CacheService.getCachedVideoPath(media.videoUrl);
    final mediaSource = cachedVideoPath ?? media.videoUrl;

    if (!mounted) return;
    await player.open(mk.Media(mediaSource), play: false);
    
    if (!mounted) return;
    setState(() {
      _playerInitialized = true;
    });

    if (widget.vocabulary.timestampMs != null) {
      if (!mounted) return;
      // Seek to timestamp
      await player.stream.buffer.first; // wait for buffer
      if (!mounted) return;
      await player.seek(Duration(milliseconds: widget.vocabulary.timestampMs!));
      if (!mounted) return;
      await player.pause();
    }
  }

  Future<void> _replaySentence() async {
    if (widget.vocabulary.timestampMs != null) {
      final start = (widget.vocabulary.timestampMs! - 1000) > 0
          ? widget.vocabulary.timestampMs! - 1000
          : 0;
      await player.seek(Duration(milliseconds: start));
      await player.play();
    }
  }

  Future<void> _generateDefinition() async {
    EasyLoading.show(status: '生成释义...');
    try {
      final prompt = '请提供单词 "${widget.vocabulary.word}" 的简明中文释义，不要包含额外解释。';
      final definition = await AIService().sendMessage(prompt);
      await VocabularyService().updateTranslation(widget.vocabulary.id, definition);
      EasyLoading.dismiss();
    } catch (e) {
      EasyLoading.showError('生成失败');
    }
  }

  Future<void> _startAnalysis() async {
    setState(() {
      _isAnalyzing = true;
      _aiAnalysis = '';
      _thinking = '';
    });

    try {
      final prompt = '请详细解析单词/短语 "${widget.vocabulary.word}"。\n'
          '上下文例句: "${widget.vocabulary.sentence ?? ''}"\n\n'
          '请按照 Markdown 格式输出，包含以下内容：\n'
          '1. **中文释义**：列出所有常见含义，按词性（如 n./v./adj.）分类罗列，越详细越好。\n'
          '2. **英文释义**：简明的英文解释。\n'
          '3. **语法与搭配**：结合上下文分析语法结构，或常用固定搭配。\n'
          '4. **扩展例句**：提供 2-3 个其他语境下的中英对照例句。';

      final stream = AIService().streamChat(prompt);

      await for (final chunk in stream) {
        if (!mounted) return;
        setState(() {
          if (chunk.reasoningContent != null)
            _thinking += chunk.reasoningContent!;
          if (chunk.content != null)
            _aiAnalysis = (_aiAnalysis ?? '') + chunk.content!;
        });
      }

      if (mounted && _aiAnalysis != null && _aiAnalysis!.isNotEmpty) {
        await VocabularyService()
            .updateAiAnalysis(widget.vocabulary.id, _aiAnalysis!);
      }
    } catch (e) {
      setState(() {
        _aiAnalysis = '分析失败: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = !Responsive.isMobile(context);
    
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(title: Text(widget.vocabulary.word)),
      body: isWide ? _buildWideLayout() : _buildMobileLayout(),
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildVideoPlayer(),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWordHeader(),
                const SizedBox(height: 24),
                _buildSentenceSection(),
                const SizedBox(height: 32),
                _buildAiSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWideLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: _buildVideoPlayer(),
                ),
                const SizedBox(height: 24),
                _buildSentenceSection(),
              ],
            ),
          ),
        ),
        VerticalDivider(
           width: 1, 
           color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.5)
        ),
        Expanded(
          flex: 6,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildWordHeader(),
                const SizedBox(height: 32),
                _buildAiSection(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoPlayer() {
    if (!_playerInitialized) return const SizedBox.shrink();
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        color: Colors.black,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Video(controller: controller),
            IconButton(
              onPressed: _replaySentence,
              icon: const Icon(Icons.replay_circle_filled,
                  size: 64, color: Colors.white),
              tooltip: '重听原句',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWordHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.vocabulary.word,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        StreamBuilder<Vocabulary?>(
            stream: VocabularyService().watchTerm(widget.vocabulary.id),
            builder: (context, snapshot) {
              final updated = snapshot.data ?? widget.vocabulary;
              if (updated.translation != null) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          updated.translation!,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.secondary,
                                    height: 1.4,
                                  ),
                        ),
                      ),
                      IconButton(
                        onPressed: _generateDefinition,
                        icon: const Icon(Icons.refresh, size: 20),
                        tooltip: '重新生成释义',
                        visualDensity: VisualDensity.compact,
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
      ],
    );
  }

  Widget _buildSentenceSection() {
    if (widget.vocabulary.sentence == null) return const SizedBox.shrink();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '原句',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.outline,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest
                .withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant),
          ),
          child: Text(
            widget.vocabulary.sentence!,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
          ),
        ),
      ],
    );
  }

  Widget _buildAiSection() {
    return StreamBuilder<Vocabulary?>(
        stream: VocabularyService().watchTerm(widget.vocabulary.id),
        builder: (context, snapshot) {
          final updated = snapshot.data ?? widget.vocabulary;
          final displayContent =
              _isAnalyzing ? _aiAnalysis : (updated.aiAnalysis ?? _aiAnalysis);
          final hasContent =
              displayContent != null && displayContent.isNotEmpty;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!_isAnalyzing)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _startAnalysis,
                    icon: const Icon(Icons.auto_awesome),
                    label: Text(hasContent ? '重新 AI 解析' : 'AI 深度解析'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      backgroundColor: hasContent
                          ? Theme.of(context).colorScheme.surfaceContainerHighest
                          : Theme.of(context).colorScheme.primary,
                      foregroundColor: hasContent
                          ? Theme.of(context).colorScheme.onSurfaceVariant
                          : Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ),
              if (_thinking.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest
                        .withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.psychology,
                              size: 16,
                              color: Theme.of(context).colorScheme.tertiary),
                          const SizedBox(width: 8),
                          Text('思考过程',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .tertiary)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _thinking,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              fontFamily: 'monospace',
                            ),
                      ),
                    ],
                  ),
                ),
              ],
              if (hasContent) ...[
                const SizedBox(height: 24),
                Row(
                  children: [
                    Icon(Icons.analytics_outlined,
                        color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      'AI 解析',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: Theme.of(context)
                            .colorScheme
                            .outlineVariant
                            .withOpacity(0.5)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: MarkdownBody(
                    data: displayContent!,
                    selectable: true,
                    styleSheet:
                        MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
                      p: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(height: 1.6),
                      h1: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary),
                      h2: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.secondary),
                      strong: const TextStyle(fontWeight: FontWeight.bold),
                      listBullet:
                          TextStyle(color: Theme.of(context).colorScheme.primary),
                    ),
                  ),
                ),
              ],
            ],
          );
        });
  }
}
