import 'package:flutter/material.dart';

enum DictationMode { normal, aiCloze, interpretation }

class DictationModeSelector extends StatelessWidget {
  final DictationMode mode;
  final ValueChanged<DictationMode> onModeChanged;

  const DictationModeSelector({
    super.key,
    required this.mode,
    required this.onModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('普通听写'),
            selected: mode == DictationMode.normal,
            onSelected: (v) {
              if (v) onModeChanged(DictationMode.normal);
            },
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('AI 挖空模式'),
            selected: mode == DictationMode.aiCloze,
            onSelected: (v) {
              if (v) onModeChanged(DictationMode.aiCloze);
            },
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('释义作答'),
            selected: mode == DictationMode.interpretation,
            onSelected: (v) {
              if (v) onModeChanged(DictationMode.interpretation);
            },
          ),
        ],
      ),
    );
  }
}
