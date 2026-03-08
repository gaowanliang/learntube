import 'package:flutter/material.dart';

import '../../../widgets/ai_response_display.dart';

class AiFeedbackCard extends StatelessWidget {
  final String feedback;

  const AiFeedbackCard({super.key, required this.feedback});

  @override
  Widget build(BuildContext context) {
    if (feedback.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.tertiaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.tertiaryContainer,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.smart_toy,
                size: 16,
                color: Theme.of(context).colorScheme.tertiary,
              ),
              const SizedBox(width: 8),
              Text(
                'AI 点评',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.tertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AiResponseDisplay(
            content: feedback,
            isThinking: feedback == 'AI 思考中...', // Simple check for loading
            placeHolderText: 'AI 正在分析您的发音和拼写...',
          ),
        ],
      ),
    );
  }
}
