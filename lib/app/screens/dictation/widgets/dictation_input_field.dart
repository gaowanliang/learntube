import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DictationInputField extends StatelessWidget {
  final TextEditingController controller;
  final bool isEnabled;
  final VoidCallback? onSubmitted;

  const DictationInputField({
    super.key,
    required this.controller,
    required this.isEnabled,
    this.onSubmitted,
  });

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      final text = data!.text!;
      final selection = controller.selection;
      
      // Insert at cursor or append
      if (selection.isValid && selection.start >= 0) {
        final newText = controller.text.replaceRange(
          selection.start,
          selection.end,
          text,
        );
        controller.value = TextEditingValue(
          text: newText,
          selection: TextSelection.collapsed(
            offset: selection.start + text.length,
          ),
        );
      } else {
        controller.text = text;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: isEnabled,
      maxLines: 4, 
      minLines: 2,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => onSubmitted?.call(),
      decoration: InputDecoration(
        hintText: '在这里输入听到的内容...',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        contentPadding: const EdgeInsets.all(16),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: '粘贴 (Ctrl+V)',
              icon: const Icon(Icons.paste, size: 20),
              onPressed: isEnabled ? _pasteFromClipboard : null,
            ),
            IconButton(
              tooltip: '清空',
              icon: const Icon(Icons.clear, size: 20),
              onPressed: isEnabled ? controller.clear : null,
            ),
          ],
        ),
      ),
    );
  }
}
