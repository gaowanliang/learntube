import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import '../../../../services/ai_service.dart';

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
  String _thinking = '';
  String _translation = '';
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.initialTranslation != null &&
        widget.initialTranslation!.isNotEmpty) {
      _translation = widget.initialTranslation!;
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
        _thinking = '';
        _translation = '';
      });

      await for (final chunk in stream) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          if (chunk.reasoningContent != null) {
            _thinking += chunk.reasoningContent!;
          }
          if (chunk.content != null) {
            _translation += chunk.content!;
          }
        });
      }

      if (mounted && widget.onSave != null && _translation.isNotEmpty) {
        widget.onSave!(_translation);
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
                  if (_isLoading && _thinking.isEmpty && _translation.isEmpty)
                    const Center(child: CircularProgressIndicator()),

                  if (_error != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '翻译失败: $_error\n请检查设置中的 Key 是否正确。',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                    ),

                  if (_thinking.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.psychology,
                                size: 16,
                                color: Theme.of(context).colorScheme.tertiary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '思考过程',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.tertiary,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _thinking,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                  fontFamily: 'monospace',
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  if (_translation.isNotEmpty)
                    Text(
                      _translation,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                        height: 1.6,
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
}
