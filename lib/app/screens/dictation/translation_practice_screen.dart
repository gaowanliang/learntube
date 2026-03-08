import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import '../../../core/utils/responsive.dart';
import '../../widgets/ai_response_display.dart';
import 'models/subtitle_entry.dart';
import '../../../services/ai_service.dart';
import '../../../services/translation_service.dart';
import 'translation_history_screen.dart';

enum TranslationMode {
  zhToEn, // 汉译英: Show Zh (AI generated), User inputs En
  enToZh, // 英译汉: Show En (Subtitle), User inputs Zh
}

class TranslationPracticeScreen extends ConsumerStatefulWidget {
  final List<SubtitleEntry> subtitles;
  final int? initialSessionId;

  const TranslationPracticeScreen({
    super.key,
    required this.subtitles,
    this.initialSessionId,
  });

  @override
  ConsumerState<TranslationPracticeScreen> createState() =>
      _TranslationPracticeScreenState();
}

class _TranslationPracticeScreenState
    extends ConsumerState<TranslationPracticeScreen> {
  TranslationMode _mode = TranslationMode.zhToEn;
  int _currentIndex = 0;
  String? _questionText;
  int? _currentPracticeId;

  // Loading state for question generation or initial answer check
  bool _isLoading = false;

  final TextEditingController _answerController = TextEditingController();
  final TextEditingController _followUpController = TextEditingController();

  // Chat history for AI evaluation and follow-up
  List<Map<String, String>> _messages = [];
  bool _isChatLoading = false;
  int? _currentScore;
  String? _currentTags;

  bool _showAnswer = false;
  late SubtitleEntry _currentSubtitle;

  bool _filterShortSentences = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialSessionId != null) {
      _loadSession(widget.initialSessionId!);
    } else if (widget.subtitles.isNotEmpty) {
      _pickRandomSubtitle();
    }
  }

  Future<void> _loadSession(int id) async {
    setState(() => _isLoading = true);
    final data = await TranslationService().getSessionData(id);
    if (data != null) {
      _currentPracticeId = data.practice.id;
      _mode = data.practice.translationMode.contains('zhToEn')
          ? TranslationMode.zhToEn
          : TranslationMode.enToZh;
      _questionText = data.practice.questionText;
      _answerController.text = data.practice.userAnswer;
      _showAnswer = true;

      // Construct fake subtitle entry just for display text
      _currentSubtitle = SubtitleEntry(
        index: data.practice.subtitleIndex ?? 0,
        startTime: Duration.zero,
        endTime: Duration.zero,
        text: data.practice.originalText,
      );

      _messages = data.chats
          .map((c) => {'role': c.role, 'content': c.content})
          .toList();

      _currentScore = data.practice.score;
      _currentTags = data.practice.tags;

      if (mounted) setState(() => _isLoading = false);
    } else {
      if (widget.subtitles.isNotEmpty) {
        _pickRandomSubtitle();
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _pickRandomSubtitle() {
    if (widget.subtitles.isEmpty) return;
    setState(() {
      int attempts = 0;
      do {
        _currentIndex =
            (DateTime.now().microsecondsSinceEpoch % widget.subtitles.length);
        _currentSubtitle = widget.subtitles[_currentIndex];
        attempts++;
      } while (_filterShortSentences &&
          (_currentSubtitle.text.length < 20 ||
              _currentSubtitle.text.split(' ').length < 4) &&
          attempts < 20);

      _questionText = null;
      _currentPracticeId = null; // Clear practice ID
      _messages = []; // Clear chat history
      _showAnswer = false;
      _answerController.clear();
      _followUpController.clear();
      _isLoading = true;
    });
    _generateQuestion();
  }

  Future<void> _generateQuestion() async {
    final aiService = AIService();

    if (_currentSubtitle.text.trim().isEmpty) {
      _pickRandomSubtitle();
      return;
    }

    if (_mode == TranslationMode.enToZh) {
      if (mounted) {
        setState(() {
          _questionText = _currentSubtitle.text;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _isLoading = true;
          _questionText = null;
        });
      }

      String fullResponse = '';
      try {
        await for (final chunk in aiService.streamChat(
          """
Translate the following English sentence into Chinese.
If the sentence contains proper nouns (names of people, places, specialized terms), please include the original English text in parentheses immediately after the Chinese translation.
Output ONLY the translated sentence with these inline parenthetical notes if applicable. Do not add any other text.

Sentence: ${_currentSubtitle.text}
""",
          systemMessage:
              "You are a professional translator. Output clean text without markdown.",
        )) {
          if (chunk.content != null) {
            debugPrint('API Chunk: "${chunk.content}"');
            fullResponse += chunk.content!;
            if (mounted) {
              setState(() {
                _questionText = fullResponse;
              });
            }
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error generating question: $e')),
          );
        }
      }

      if (mounted) {
        setState(() {
          _questionText = fullResponse.trim();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _checkAnswer() async {
    if (_answerController.text.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _showAnswer = true;
      _messages = []; // Reset messages on new check
      _isChatLoading = true;
      _currentScore = null;
      _currentTags = null;
    });

    final aiService = AIService();

    // 1. Get Score and Tags independently
    try {
      final scoringPrompt =
          """
I am practicing translation (${_mode == TranslationMode.zhToEn ? 'Chinese to English' : 'English to Chinese'}).
Original: "${_currentSubtitle.text}"
My Translation: "${_answerController.text}"

Evaluate my translation and output a JSON object with:
- "score": integer 0-10
- "tags": string (comma separated brief tags like "Grammar Error", "Perfect", "Typos")

Output JSON ONLY. No markdown.
""";

      String scoringResponse = '';
      await for (final chunk in aiService.streamChat(scoringPrompt)) {
        if (chunk.content != null) {
          scoringResponse += chunk.content!;
        }
      }

      // Try to clean potential JSON markdown wrappers
      scoringResponse = scoringResponse
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();

      final Map<String, dynamic> jsonScore = jsonDecode(scoringResponse);
      setState(() {
        _currentScore = jsonScore['score'];
        _currentTags = jsonScore['tags'];
      });
    } catch (e) {
      debugPrint("Error getting score: $e");
    }

    // 2. Stream Detailed Evaluation (Using Original Prompts)
    String prompt;
    if (_mode == TranslationMode.zhToEn) {
      prompt =
          """
I am practicing translation (Chinese to English).
Original English Reference: "${_currentSubtitle.text}"
The Question (Chinese): "$_questionText"
My Translation: "${_answerController.text}"

Please evaluate my translation. 
1. Is it semantically correct compared to the original reference?
2. Give it a score from 0 to 10.
3. Provide corrections or better ways to say it if needed.
Reply in Chinese.
""";
    } else {
      prompt =
          """
I am practicing translation (English to Chinese).
Original English: "${_currentSubtitle.text}"
My Chinese Translation: "${_answerController.text}"

Please evaluate my translation.
1. Is it accurate?
2. Give it a score from 0 to 10.
3. Provide corrections if needed.
""";
    }

    // Add system message and initial user prompt
    final initialMessages = [
      {'role': 'system', 'content': "You are a helpful language tutor."},
      {'role': 'user', 'content': prompt},
    ];

    setState(() {
      _messages = List.from(initialMessages);
      // Add a placeholder for assistant response
      _messages.add({'role': 'assistant', 'content': ''});
    });

    String feedback = '';
    try {
      await for (final chunk in aiService.streamChatWithHistory(
        initialMessages,
      )) {
        if (chunk.content != null) {
          feedback += chunk.content!;
          if (mounted) {
            setState(() {
              _messages.last['content'] = feedback;
            });
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.last['content'] = "Error evaluating answer: $e";
        });
      }
    }

    if (mounted) {
      // Save practice to database
      try {
        final id = await TranslationService().savePractice(
          originalText: _currentSubtitle.text,
          questionText: _questionText,
          userAnswer: _answerController.text,
          translationMode: _mode.name,
          score: _currentScore,
          tags: _currentTags,
          messages: _messages,
        );
        _currentPracticeId = id;
      } catch (e) {
        debugPrint('Failed to save practice: $e');
      }

      setState(() {
        _isLoading = false;
        _isChatLoading = false;
      });
    }
  }

  Future<void> _sendFollowUp() async {
    if (_followUpController.text.trim().isEmpty) return;

    final text = _followUpController.text.trim();
    _followUpController.clear();

    setState(() {
      _messages.add({'role': 'user', 'content': text});
      _messages.add({'role': 'assistant', 'content': ''}); // Placeholder
      _isChatLoading = true;
    });

    final aiService = AIService();
    String response = '';

    // Prepare history for API (excluding the last placeholder)
    final historyToSend = _messages.sublist(0, _messages.length - 1);

    try {
      await for (final chunk in aiService.streamChatWithHistory(
        historyToSend,
      )) {
        if (chunk.content != null) {
          response += chunk.content!;
          if (mounted) {
            setState(() {
              _messages.last['content'] = response;
            });
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.last['content'] = "Error: $e";
        });
      }
    }

    if (mounted) {
      // Save new messages to database
      if (_currentPracticeId != null) {
        try {
          // Save User Message
          await TranslationService().addChatMessage(
            _currentPracticeId!,
            'user',
            text,
          );
          // Save Assistant Message
          await TranslationService().addChatMessage(
            _currentPracticeId!,
            'assistant',
            response,
          );
        } catch (e) {
          debugPrint('Failed to save chat messages: $e');
        }
      }

      setState(() {
        _isChatLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _answerController.dispose();
    _followUpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.initialSessionId == null && widget.subtitles.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('翻译练习')),
        body: const Center(child: Text('没有找到字幕数据')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('翻译练习'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TranslationHistoryScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Responsive(
        mobile: _buildMobileLayout(),
        tablet: _buildWideLayout(),
        desktop: _buildWideLayout(),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildModeSelector(),
          const SizedBox(height: 24),
          _buildQuestionCard(),
          const SizedBox(height: 24),
          _buildInputSection(),
          const SizedBox(height: 24),
          _buildActionButtons(),
          const SizedBox(height: 24),
          if (_messages.isNotEmpty) _buildChatSection(),
        ],
      ),
    );
  }

  Widget _buildWideLayout() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Column
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildModeSelector(),
                  const SizedBox(height: 32),
                  _buildQuestionCard(),
                  const SizedBox(height: 24),
                  _buildInputSection(),
                  const SizedBox(height: 24),
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
          const SizedBox(width: 32),
          // Vertical Divider
          Container(
            width: 1,
            height: 900,
            color: Theme.of(
              context,
            ).colorScheme.outlineVariant.withOpacity(0.5),
          ),
          const SizedBox(width: 32),
          // Right Column
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_messages.isNotEmpty)
                    _buildChatSection()
                  else
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.auto_awesome_outlined,
                              size: 48,
                              color: Theme.of(context).colorScheme.outline,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "提交答案后在此处查看 AI 评价",
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.outline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeSelector() {
    if (widget.initialSessionId != null) {
      return Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _mode == TranslationMode.zhToEn
                    ? Icons.language
                    : Icons.translate,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                _mode == TranslationMode.zhToEn ? '汉译英' : '英译汉',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      );
    }
    return Center(
      child: Column(
        children: [
          SwitchListTile(
            title: const Text("跳过短句"),
            value: _filterShortSentences,
            onChanged: (val) {
              setState(() {
                _filterShortSentences = val;
              });
            },
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 40),
          ),
          SegmentedButton<TranslationMode>(
            segments: const [
              ButtonSegment<TranslationMode>(
                value: TranslationMode.zhToEn,
                label: Text('汉译英'),
                icon: Icon(Icons.language),
              ),
              ButtonSegment<TranslationMode>(
                value: TranslationMode.enToZh,
                label: Text('英译汉'),
                icon: Icon(Icons.translate),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (Set<TranslationMode> newSelection) {
              if (newSelection.isNotEmpty) {
                final newMode = newSelection.first;
                if (newMode != _mode) {
                  setState(() {
                    _mode = newMode;
                    _pickRandomSubtitle();
                  });
                }
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard() {
    return Card(
      elevation: 0,
      color: Theme.of(
        context,
      ).colorScheme.surfaceContainerHighest.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              _mode == TranslationMode.zhToEn ? "请翻译成英语" : "请翻译成中文",
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 24),
            if (_mode == TranslationMode.enToZh)
              Text(
                _questionText ?? "",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              )
            else
              AiResponseDisplay(
                content: _questionText ?? '',
                isThinking: _isLoading,
                placeHolderText: '正在等待 API 响应...',
                thinkingTitle: 'AI 深度思考中...',
                showThinkingUi: false,
                styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                    .copyWith(
                      p: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: WrapAlignment.center,
                    ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputSection() {
    return TextField(
      controller: _answerController,
      maxLines: 5,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        hintText: _mode == TranslationMode.zhToEn
            ? "在此输入英语翻译..."
            : "在此输入中文翻译...",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        contentPadding: const EdgeInsets.all(20),
      ),
    );
  }

  Widget _buildActionButtons() {
    if (widget.initialSessionId != null) {
      return const SizedBox.shrink();
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          flex: 3,
          child: FilledButton.icon(
            onPressed: (_isLoading || _questionText == null)
                ? null
                : _checkAnswer,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            icon: _isLoading && _showAnswer && _isChatLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check_circle_outline),
            label: const Text("提交答案"),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _isLoading ? null : _pickRandomSubtitle,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            icon: const Icon(Icons.refresh),
            label: const Text("下一题"),
          ),
        ),
      ],
    );
  }

  Widget _buildChatSection() {
    final lastAssistantMessage = _messages.lastWhere(
      (m) => m['role'] == 'assistant',
      orElse: () => {'content': ''},
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.secondaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.assessment,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                "AI 评价",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (_currentScore != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _currentScore! >= 8
                          ? Colors.green.withOpacity(0.1)
                          : _currentScore! >= 6
                          ? Colors.orange.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      _currentScore.toString(),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _currentScore! >= 8
                            ? Colors.green
                            : _currentScore! >= 6
                            ? Colors.orange
                            : Colors.red,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "评分",
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        if (_currentTags != null)
                          Wrap(
                            spacing: 4,
                            children: _currentTags!.split(',').map((tag) {
                              return Chip(
                                label: Text(
                                  tag.trim(),
                                  style: const TextStyle(fontSize: 10),
                                ),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                labelPadding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          // Display the entire conversation or just the latest?
          // Requirements said "allow user to ask more questions", so maybe a chat interface style
          // For simplicity in this layout, let's show the messages in a list
          ..._messages.where((m) => m['role'] != 'system').map((msg) {
            final isUser = msg['role'] == 'user';
            // Skip the initial user prompt which is the huge template text
            if (isUser &&
                msg['content']!.contains("I am practicing translation")) {
              return const SizedBox.shrink();
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isUser)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          msg['content']!,
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    )
                  else
                    AiResponseDisplay(
                      content: msg['content']!,
                    ),
                ],
              ),
            );
          }),

          if (_mode == TranslationMode.zhToEn) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(),
            ),
            Text("原始字幕参考:", style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _currentSubtitle.text,
                style: const TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey,
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),

          // Follow-up Input
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _followUpController,
                  decoration: const InputDecoration(
                    hintText: "对 AI 的评价有疑问？继续提问...",
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  onSubmitted: (_) => _isChatLoading ? null : _sendFollowUp(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _isChatLoading ? null : _sendFollowUp,
                icon: _isChatLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.send),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
