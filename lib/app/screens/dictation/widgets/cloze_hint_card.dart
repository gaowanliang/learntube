import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import '../../../widgets/ai_response_display.dart';

class ClozeHintCard extends StatelessWidget {
  final String hintText;
  final bool isGenerating;
  final VoidCallback onRefresh;
  final VoidCallback onFill;

  const ClozeHintCard({
    super.key,
    required this.hintText,
    this.isGenerating = false,
    required this.onRefresh,
    required this.onFill,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'AI 提示',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSecondaryContainer,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 20),
                    padding: EdgeInsets.zero,
                    tooltip: '重新生成',
                    onPressed: onRefresh, //isGenerating ? null : onRefresh,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              AiResponseDisplay(
                content: (isGenerating && hintText == 'AI 正在生成挖空提示...')
                    ? ''
                    : hintText,
                isThinking: isGenerating,
                placeHolderText: '正在等待 API 响应...',
                thinkingTitle: 'AI 深度思考中...',
                showThinkingUi: false,
              ),
              const SizedBox(height: 8),
              if (!hintText.startsWith('AI') &&
                  !isGenerating) // Don't show buttons if loading
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        final cleanText = hintText
                            .replaceAll(
                              RegExp(
                                r'<think>[\s\S]*?</think>',
                                caseSensitive: false,
                              ),
                              '',
                            )
                            .trim();
                        Clipboard.setData(ClipboardData(text: cleanText));
                        EasyLoading.showToast('已复制 AI 提示');
                      },
                      icon: const Icon(Icons.copy, size: 16),
                      label: const Text('复制'),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: onFill,
                      icon: const Icon(Icons.format_paint, size: 16),
                      label: const Text('填入输入框'),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
