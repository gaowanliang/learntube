import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

class AiResponseDisplay extends StatefulWidget {
  final String content;
  final bool isThinking;
  final String placeHolderText;
  final String thinkingTitle;
  final MarkdownStyleSheet? styleSheet;
  final bool showThinkingUi;

  const AiResponseDisplay({
    super.key,
    required this.content,
    this.isThinking = false,
    this.placeHolderText = 'Thinking...',
    this.thinkingTitle = 'Thinking Process',
    this.styleSheet,
    this.showThinkingUi = true,
  });

  @override
  State<AiResponseDisplay> createState() => _AiResponseDisplayState();
}

class _AiResponseDisplayState extends State<AiResponseDisplay>
    with SingleTickerProviderStateMixin {
  bool _isThoughtExpanded = false;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Parses content to separate <think>...</think> block
  (String? thought, String finalResponse) _parseContent(String fullContent) {
    if (fullContent.isEmpty) return (null, '');

    // Use RegEx to find <think> tag case-insensitively
    final thinkStartMatch = RegExp(
      r'<think>',
      caseSensitive: false,
    ).firstMatch(fullContent);

    if (thinkStartMatch == null) return (null, fullContent);

    final thinkStart = thinkStartMatch.start;
    final thinkTagLength =
        thinkStartMatch.end - thinkStart; // Should be 7 for <think>

    final prefix = fullContent.substring(0, thinkStart);

    // Use RegEx to find </think> tag case-insensitively
    final thinkEndMatch = RegExp(
      r'</think>',
      caseSensitive: false,
    ).firstMatch(fullContent);
    final thinkEnd = thinkEndMatch?.start ?? -1;

    // Case 1: Still generating thought (incomplete tag or no closing tag yet)
    if (thinkEnd == -1 || thinkEnd < thinkStart) {
      if (fullContent.length < thinkStart + thinkTagLength) {
        return ('', prefix);
      }
      final thoughtPart = fullContent.substring(thinkStart + thinkTagLength);
      return (thoughtPart, prefix);
    }

    // Case 2: Complete thought block
    // Ensure we don't crash if indices are weird, though regex logic should hold
    if (thinkEnd > thinkStart + thinkTagLength) {
      final thoughtPart = fullContent.substring(
        thinkStart + thinkTagLength,
        thinkEnd,
      );
      final restPart = fullContent.substring(thinkEndMatch!.end).trim();
      return (thoughtPart, prefix + restPart);
    }

    // Fallback for malformed/overlapping tags
    return (null, fullContent);
  }

  @override
  Widget build(BuildContext context) {
    // debugPrint('AiResponseDisplay content: "${widget.content}"');
    // 1. Initial Empty State
    if (widget.content.isEmpty && widget.isThinking) {
      return _buildThinkingPlaceholder();
    }

    final (thought, finalResponse) = _parseContent(widget.content);

    // Check if we found a thought block, or if we are still processing one
    // Note: If thought != null, we found the opening tag.
    final isThinkingBlock =
        thought != null &&
        !RegExp(r'</think>', caseSensitive: false).hasMatch(widget.content);

    // 2. Hidden Thinking UI Mode (e.g. Exam Mode)
    if (!widget.showThinkingUi) {
      final hasNoContent = finalResponse.trim().isEmpty;

      // If we found a thought block (or represent it as such), and there's no final response yet.
      // This covers the case where we are streaming the <think> content.
      if (thought != null && hasNoContent) {
        return _buildThinkingPlaceholder(text: widget.thinkingTitle);
      }

      // If we have content, show it.
      if (!hasNoContent) {
        return MarkdownBody(
          data: finalResponse,
          styleSheet:
              widget.styleSheet ??
              MarkdownStyleSheet.fromTheme(
                Theme.of(context),
              ).copyWith(p: Theme.of(context).textTheme.bodyMedium),
        );
      }

      // Edge case: thought is null (no <think> tag found yet), but content is not empty.
      // e.g. streaming "O" -> "Ok" -> "Okay" ... before <think> appears (unlikely but possible).
      // Or streaming just whitespace.
      // If we are still "thinking" (isThinking=true) and content is essentially empty/noise,
      // we might want to keep showing the placeholder to avoid flickering.
      if (widget.isThinking && hasNoContent) {
        return _buildThinkingPlaceholder();
      }
    }

    // 3. Normal Mode (Show Thinking UI)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showThinkingUi && thought != null) ...[
          _buildThoughtSection(thought, isThinkingBlock && widget.isThinking),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
        ],
        // The actual response
        if (finalResponse.isNotEmpty)
          MarkdownBody(
            data: finalResponse,
            styleSheet:
                widget.styleSheet ??
                MarkdownStyleSheet.fromTheme(
                  Theme.of(context),
                ).copyWith(p: Theme.of(context).textTheme.bodyMedium),
          )
        else if (widget.isThinking && thought == null)
          // Fallback if content is empty but isThinking is true
          _buildThinkingPlaceholder(),
      ],
    );
  }

  Widget _buildThoughtSection(String thought, bool isStillThinking) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.outlineVariant.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () =>
                setState(() => _isThoughtExpanded = !_isThoughtExpanded),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  if (isStillThinking)
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colorScheme.secondary,
                      ),
                    )
                  else
                    Icon(
                      Icons.psychology,
                      size: 16,
                      color: colorScheme.secondary,
                    ),
                  const SizedBox(width: 8),
                  Text(
                    widget.thinkingTitle,
                    style: TextStyle(
                      color: colorScheme.secondary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    _isThoughtExpanded ? Icons.expand_less : Icons.expand_more,
                    size: 20,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (_isThoughtExpanded)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Text(
                thought.trim(),
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildThinkingPlaceholder({String? text}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 16,
              width: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: 0.5 + (_controller.value * 0.5),
                  child: Text(text ?? widget.placeHolderText),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
