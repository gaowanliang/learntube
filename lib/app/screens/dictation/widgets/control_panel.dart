import 'package:flutter/material.dart';

enum DictationState { playing, waiting, dictating, reviewing }

class ControlPanel extends StatelessWidget {
  final DictationState state;
  final VoidCallback onStartDictation;
  final VoidCallback onCheckAnswer;
  final VoidCallback onShowAnswer;
  final VoidCallback onNext;
  final VoidCallback onReplay;
  final VoidCallback onTranslate;
  final VoidCallback onAnalyze;
  final VoidCallback onEvaluate;
  final VoidCallback? onPrevious;
  final bool allowReplay;
  final String startButtonLabel;
  final String checkButtonLabel;
  final String evaluateTooltip;

  const ControlPanel({
    super.key,
    required this.state,
    required this.onStartDictation,
    required this.onCheckAnswer,
    required this.onShowAnswer,
    required this.onNext,
    required this.onReplay,
    required this.onTranslate,
    required this.onAnalyze,
    required this.onEvaluate,
    required this.onPrevious,
    this.allowReplay = true,
    this.startButtonLabel = '开始听写',
    this.checkButtonLabel = '检查',
    this.evaluateTooltip = 'AI 评价',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (state == DictationState.waiting) ...[
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onStartDictation,
              icon: const Icon(Icons.mic),
              label: Text(startButtonLabel),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (allowReplay)
                TextButton.icon(
                  onPressed: onReplay,
                  icon: const Icon(Icons.replay, size: 16),
                  label: const Text('再听一遍'),
                )
              else
                Text(
                  '释义模式：每句只听一遍',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              Row(
                children: [
                  IconButton(
                    onPressed: onTranslate,
                    icon: const Icon(Icons.translate),
                    tooltip: '翻译',
                  ),
                  IconButton(
                    onPressed: onAnalyze,
                    icon: const Icon(Icons.auto_awesome),
                    tooltip: 'AI 深度解析',
                  ),
                ],
              ),
            ],
          ),
        ],
        if (state == DictationState.dictating) ...[
          Row(
            children: [
              if (allowReplay) ...[
                IconButton.filledTonal(
                  onPressed: onReplay,
                  icon: const Icon(Icons.replay),
                  tooltip: '重听',
                ),
                const SizedBox(width: 8),
              ],
              IconButton.filledTonal(
                onPressed: onEvaluate,
                icon: const Icon(Icons.psychology),
                tooltip: evaluateTooltip,
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.tertiaryContainer,
                  foregroundColor: Theme.of(
                    context,
                  ).colorScheme.onTertiaryContainer,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: onAnalyze,
                icon: const Icon(Icons.auto_awesome),
                tooltip: 'AI 深度解析',
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onCheckAnswer,
                  icon: const Icon(Icons.check),
                  label: Text(checkButtonLabel),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ],
        if (state == DictationState.reviewing) ...[
          _buildNavButtons(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (allowReplay)
                TextButton.icon(
                  onPressed: onReplay,
                  icon: const Icon(Icons.replay, size: 16),
                  label: const Text('再听一遍'),
                ),
              TextButton.icon(
                onPressed: onTranslate,
                icon: const Icon(Icons.translate, size: 16),
                label: const Text('翻译'),
              ),
              TextButton.icon(
                onPressed: onAnalyze,
                icon: const Icon(Icons.auto_awesome, size: 16),
                label: const Text('深度解析'),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildNavButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FilledButton.tonal(onPressed: onPrevious, child: const Text('上一句')),
        const SizedBox(width: 24),
        FilledButton.tonal(onPressed: onNext, child: const Text('下一句')),
      ],
    );
  }
}
