import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import '../../../../services/ai_service.dart';

class AiAnalysisSheet extends StatefulWidget {
  final String text;
  final Function(String) onSaveAnalysis;
  final String? initialAnalysis;

  const AiAnalysisSheet({
    super.key,
    required this.text,
    required this.onSaveAnalysis,
    this.initialAnalysis,
  });

  @override
  State<AiAnalysisSheet> createState() => _AiAnalysisSheetState();
}

class _AiAnalysisSheetState extends State<AiAnalysisSheet> {
  final List<GlobalKey> _messageKeys = [];
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _inputController = TextEditingController();
  final List<ChatMessage> _messages = [];
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialAnalysis != null && widget.initialAnalysis!.isNotEmpty) {
      _messages.add(
        ChatMessage(role: 'assistant', content: widget.initialAnalysis!),
      );
    } else {
      _startInitialAnalysis();
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  void _startInitialAnalysis() {
    final prompt = '请详细解析以下句子，包含语法结构、生词解释和中文翻译：\n"${widget.text}"';
    _sendMessage(prompt, isSystemInit: true);
  }

  void _handleSend() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    _inputController.clear();
    _sendMessage(text);
  }

  void _sendMessage(String text, {bool isSystemInit = false}) async {
    if (_isGenerating) return;

    setState(() {
      _isGenerating = true;
      if (!isSystemInit) {
        _messages.add(ChatMessage(role: 'user', content: text));
      }
      _messages.add(
        ChatMessage(role: 'assistant', content: '', isThinking: true),
      );
    });
    _scrollToBottom();

    try {
      // Build context from previous messages if needed, but for now simple 1-turn or direct context
      String fullPrompt = text;
      if (!isSystemInit) {
        fullPrompt = 'Context: "${widget.text}"\n\nUser Question: $text';
      }

      final stream = AIService().streamChat(fullPrompt);
      String responseText = '';
      String thinkingText = '';

      await for (final chunk in stream) {
        if (!mounted) return;
        setState(() {
          final lastMsg = _messages.last;
          if (chunk.reasoningContent != null) {
            thinkingText += chunk.reasoningContent!;
            lastMsg.updatesThinking(thinkingText);
          }
          if (chunk.content != null) {
            responseText += chunk.content!;
            lastMsg.updateContent(responseText);
          }
        });
        _scrollToBottom();
      }

      // If this was the initial analysis (or significantly long), save it?
      // User said "also can enter database".
      // We should probably save the *first* analysis or provide a manual save.
      // Or maybe we save the whole conversation? The DB only has `aiAnalysis` text column.
      // Let's save the 'assistant' responses concatenated or just the last one.
      // For simplicity, let's just save the INITIAL analysis if it was the first run.
      if (isSystemInit) {
        widget.onSaveAnalysis(responseText);
      }
    } catch (e) {
      setState(() {
        _messages.last.updateContent('Error: $e');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
          _messages.last.finishThinking();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.95, // Nearly full screen
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text('AI 解析', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),

          // 完整的句子显示区域
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest.withOpacity(0.3),
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).dividerColor.withOpacity(0.3),
                ),
              ),
            ),
            child: Text(
              widget.text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                height: 1.3,
              ),
            ),
          ),

          // Chat Area
          Expanded(
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg.role == 'user';
                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.85,
                    ),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser
                          ? Theme.of(context).colorScheme.primaryContainer
                          : Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(isUser ? 16 : 4),
                        bottomRight: Radius.circular(isUser ? 4 : 16),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (msg.thinking.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.psychology, size: 12),
                                    SizedBox(width: 4),
                                    Text(
                                      'Thinking...',
                                      style: TextStyle(fontSize: 10),
                                    ),
                                  ],
                                ),
                                Text(
                                  msg.thinking,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        MarkdownBody(
                          data: msg.content,
                          selectable: true,
                          styleSheet: MarkdownStyleSheet.fromTheme(
                            Theme.of(context),
                          ).copyWith(p: const TextStyle(fontSize: 15)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Input Area
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    decoration: InputDecoration(
                      hintText: '问点什么...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onSubmitted: (_) => _handleSend(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _isGenerating ? null : _handleSend,
                  icon: _isGenerating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String role;
  String content;
  String thinking;
  bool isThinking;

  ChatMessage({
    required this.role,
    required this.content,
    this.thinking = '',
    this.isThinking = false,
  });

  void updateContent(String newContent) {
    content = newContent;
  }

  void updatesThinking(String newThinking) {
    thinking = newThinking;
  }

  void finishThinking() {
    isThinking = false;
  }
}
