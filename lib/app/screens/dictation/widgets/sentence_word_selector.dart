import 'package:flutter/material.dart';

class SentenceWordSelector extends StatefulWidget {
  final String text;
  final bool isHidden;
  final Function(String) onWordSelected;
  final VoidCallback? onReveal;

  const SentenceWordSelector({
    super.key,
    required this.text,
    required this.isHidden,
    required this.onWordSelected,
    this.onReveal,
  });

  @override
  State<SentenceWordSelector> createState() => _SentenceWordSelectorState();
}

class _SentenceWordSelectorState extends State<SentenceWordSelector> {
  final Set<int> _selectedIndices = {};
  List<String> _words = [];

  @override
  void initState() {
    super.initState();
    _updateWords();
  }

  @override
  void didUpdateWidget(covariant SentenceWordSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != oldWidget.text) {
      _selectedIndices.clear();
      _updateWords();
    }
  }

  void _updateWords() {
    // Split by any whitespace (space, newline, etc.) and filter empty strings
    _words = widget.text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  }

  void _onTapWord(int index) {
    setState(() {
      if (_selectedIndices.contains(index)) {
        _selectedIndices.remove(index);
      } else {
        _selectedIndices.add(index);
      }
    });
  }

  void _confirmSelection() {
    if (_selectedIndices.isEmpty) return;
    
    final sortedIndices = _selectedIndices.toList()..sort();
    final phrase = sortedIndices.map((i) => _words[i]).join(' ');
    
    // Cleanup punctuation
    final cleanPhrase = phrase.replaceAll(RegExp(r'[^\w\s\u4e00-\u9fa5]'), '').trim();
    
    if (cleanPhrase.isNotEmpty) {
      widget.onWordSelected(cleanPhrase);
      setState(() {
        _selectedIndices.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isHidden) {
      return InkWell(
        onTap: widget.onReveal,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.visibility_off_outlined,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(
                '点击查看答案',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.start,
            children: List.generate(_words.length, (index) {
              final word = _words[index];
              final isSelected = _selectedIndices.contains(index);

              return Material( // Use Material for ink effect
                color: isSelected ? colorScheme.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                animationDuration: const Duration(milliseconds: 200),
                child: InkWell(
                  onTap: () => _onTapWord(index),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? colorScheme.primary : Colors.transparent,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      word,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        height: 1.5,
                        color: isSelected ? colorScheme.onPrimaryContainer : null,
                        fontWeight: isSelected ? FontWeight.bold : null,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          if (_selectedIndices.isNotEmpty) ...[
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: _confirmSelection,
                icon: const Icon(Icons.add),
                label: const Text('添加到生词本'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
