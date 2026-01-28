import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/subtitle_entry.dart';

class SubtitleContextList extends StatefulWidget {
  final List<SubtitleEntry> subtitles;
  final int currentIndex;
  final Function(int) onSubtitleSelected;
  final double height;

  const SubtitleContextList({
    super.key,
    required this.subtitles,
    required this.currentIndex,
    required this.onSubtitleSelected,
    this.height = 300,
  });

  @override
  State<SubtitleContextList> createState() => _SubtitleContextListState();
}

class _SubtitleContextListState extends State<SubtitleContextList> {
  final ScrollController _scrollController = ScrollController();
  bool _showSubtitles = false; // 控制是否显示隐藏内容


  @override
  void didUpdateWidget(SubtitleContextList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != oldWidget.currentIndex) {
      _scrollToCurrent();
    }
  }

  void _scrollToCurrent() {
    if (!mounted || widget.subtitles.isEmpty) return;
    if (!_scrollController.hasClients) return;

    // YouTube 风格列表行高相对固定
    const double itemHeight = 56.0;
    
    // 使用 viewportDimension 获取实际可见高度，而不是使用 widget.height (可能是 infinity)
    final double viewportHeight = _scrollController.position.viewportDimension;

    double targetOffset = (widget.currentIndex * itemHeight) -
        (viewportHeight / 2) +
        (itemHeight / 2);

    if (targetOffset < 0) targetOffset = 0;

    final maxScroll = _scrollController.position.maxScrollExtent;
    
    _scrollController.animateTo(
      targetOffset.clamp(0, maxScroll),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.subtitles.isEmpty) return const SizedBox.shrink();

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '字幕列表',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                IconButton(
                  icon: Icon(
                    _showSubtitles ? Icons.visibility_off : Icons.visibility,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _showSubtitles = !_showSubtitles),
                  tooltip: _showSubtitles ? '隐藏内容' : '显示内容',
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: widget.subtitles.length,
              itemExtent: 56, // Fixed height for standard YouTube look
              itemBuilder: (context, index) {
                final entry = widget.subtitles[index];
                final isCurrent = index == widget.currentIndex;
                final colorScheme = Theme.of(context).colorScheme;

                return Material(
                  color: isCurrent
                      ? colorScheme.secondaryContainer.withOpacity(0.4)
                      : Colors.transparent,
                  child: InkWell(
                    onTap: () => widget.onSubtitleSelected(index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 60,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '#${index + 1}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: colorScheme.secondary.withOpacity(0.7),
                                    height: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatDuration(entry.startTime),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isCurrent
                                        ? colorScheme.primary
                                        : colorScheme.secondary,
                                    fontWeight: isCurrent
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    height: 1.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ImageFiltered(
                              imageFilter: ImageFilter.blur(
                                sigmaX: _showSubtitles ? 0 : 5,
                                sigmaY: _showSubtitles ? 0 : 5,
                              ),
                              child: Text(
                                entry.text,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isCurrent
                                      ? colorScheme.onSurface
                                      : colorScheme.onSurfaceVariant,
                                  fontWeight: isCurrent
                                      ? FontWeight.w500
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                          if (isCurrent)
                            Icon(
                              Icons.play_arrow_rounded,
                              size: 16,
                              color: colorScheme.primary,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}


