import 'package:flutter/material.dart';
import '../../../../services/ai_service.dart';
import '../../../widgets/ai_response_display.dart';

class TranslationSheet extends StatefulWidget {
  final String text;
  final String? initialTranslation;
  final Function(String)? onSave;

  const TranslationSheet({
    super.key,
    required this.text,
    this.initialTranslation,
    this.onSave,
  });

  @override
  State<TranslationSheet> createState() => _TranslationSheetState();
}

class _TranslationSheetState extends State<TranslationSheet> {
  String _fullContent = ''; // Now stores both thought and content combined
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.initialTranslation != null &&
        widget.initialTranslation!.isNotEmpty) {
      _fullContent = widget.initialTranslation!;
      _isLoading = false;
    } else {
      _startTranslation();
    }
  }

  void _startTranslation() async {
    try {
      final stream = AIService().translateToChineseStream(widget.text);

      setState(() {
        _isLoading = true;
        _error = null;
        _fullContent = '';
      });

      await for (final chunk in stream) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          if (chunk.content != null) {
            _fullContent += chunk.content!;
          }
        });
      }

      // Extract final translation for saving (removing think tags)
      if (mounted && widget.onSave != null && _fullContent.isNotEmpty) {
        String finalTranslation = _fullContent;
        if (_fullContent.contains('</think>')) {
          finalTranslation = _fullContent.split('</think>').last.trim();
        }
        widget.onSave!(finalTranslation);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.translate,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Text('AI 翻译', style: Theme.of(context).textTheme.headlineSmall),
              const Spacer(),
              if (!_isLoading && widget.initialTranslation != null)
                IconButton(
                  onPressed: _startTranslation,
                  icon: const Icon(Icons.refresh),
                  tooltip: '重新翻译',
                ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            widget.text,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_error != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '翻译失败: $_error',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                    )
                  else
                    AiResponseDisplay(
                      content: _fullContent,
                      isThinking: _isLoading && _fullContent.isEmpty,
                      placeHolderText: 'AI 正在翻译...',
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
