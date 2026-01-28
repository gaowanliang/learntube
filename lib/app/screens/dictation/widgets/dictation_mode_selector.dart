import 'package:flutter/material.dart';

class DictationModeSelector extends StatelessWidget {
  final bool isAiClozeMode;
  final ValueChanged<bool> onModeChanged;

  const DictationModeSelector({
    super.key,
    required this.isAiClozeMode,
    required this.onModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('普通模式'),
            selected: !isAiClozeMode,
            onSelected: (v) {
              if (v) onModeChanged(false);
            },
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('AI 挖空模式'),
            selected: isAiClozeMode,
            onSelected: (v) {
              if (v) onModeChanged(true);
            },
          ),
        ],
      ),
    );
  }
}
