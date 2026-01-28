class SubtitleEntry {
  final int index;
  final Duration startTime;
  final Duration endTime;
  final String text;

  SubtitleEntry({
    required this.index,
    required this.startTime,
    required this.endTime,
    required this.text,
  });

  Duration get duration => endTime - startTime;
}
