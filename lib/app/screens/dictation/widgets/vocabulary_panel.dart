import 'package:flutter/material.dart';

class VocabularyPanel extends StatelessWidget {
  final List<String> entries;
  final VoidCallback? onAddCurrentSentence;
  final bool canAddCurrentSentence;

  const VocabularyPanel({
    super.key,
    required this.entries,
    this.onAddCurrentSentence, // Optional now, since we support word selection
    this.canAddCurrentSentence = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              '生词本',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            if (onAddCurrentSentence != null)
              TextButton.icon(
                onPressed: canAddCurrentSentence ? onAddCurrentSentence : null,
                icon: const Icon(Icons.playlist_add),
                label: const Text('加入整句'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 120, // Slightly smaller
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: entries.isEmpty
              ? Center(
                  child: Text(
                    '点击单词加入生词本',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                       color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  itemBuilder: (context, index) {
                    // Show most recent first?
                    final entry = entries[entries.length - 1 - index];
                    return Text(
                      entry,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    );
                  },
                  separatorBuilder: (context, index) =>
                      const Divider(height: 12),
                  itemCount: entries.length,
                ),
        ),
      ],
    );
  }
}
