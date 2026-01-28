import 'package:flutter/material.dart';
import 'package:media_kit_video/media_kit_video.dart';

class VideoPlayerSection extends StatelessWidget {
  final VideoController controller;
  final bool isKeyboardVisible;
  final double? height; // Added height property

  const VideoPlayerSection({
    super.key,
    required this.controller,
    required this.isKeyboardVisible,
    this.height, // Initialize
  });

  @override
  Widget build(BuildContext context) {
    final targetHeight = height ?? 200.0; // Use provided height or default 200

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: isKeyboardVisible ? 0 : targetHeight,
      margin: isKeyboardVisible ? EdgeInsets.zero : const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: isKeyboardVisible
            ? []
            : [
                BoxShadow(
                  color: Theme.of(context).colorScheme.shadow.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: isKeyboardVisible
          ? const SizedBox.shrink()
          : ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: double.infinity,
                height: targetHeight,
                child: Video(controller: controller),
              ),
            ),
    );
  }
}
