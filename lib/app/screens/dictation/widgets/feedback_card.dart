import 'package:flutter/material.dart';

class FeedbackCard extends StatelessWidget {
  final String message;
  final Color color;
  final String placeholder;

  const FeedbackCard({
    super.key,
    required this.message,
    required this.color,
    this.placeholder = '',
  });

  @override
  Widget build(BuildContext context) {
    if (message.isEmpty && placeholder.isEmpty) return const SizedBox.shrink();
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        message.isEmpty ? placeholder : message,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w500,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
