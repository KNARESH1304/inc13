import 'package:flutter/material.dart';

class ProgressTracker extends StatelessWidget {
  final double progress;
  const ProgressTracker({super.key, required this.progress});

  String get _message {
    if (progress >= 1.0) return "Ready for adventure!";
    if (progress >= 0.75) return "Almost done!";
    if (progress >= 0.5) return "Halfway there!";
    if (progress >= 0.25) return "Great start!";
    return "Let's begin!";
  }

  @override
  Widget build(BuildContext context) {
    Color barColor;
    if (progress >= 0.75) {
      barColor = Colors.green;
    } else if (progress >= 0.5) {
      barColor = Colors.orange;
    } else {
      barColor = Colors.red;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(
          value: progress,
          minHeight: 10,
          backgroundColor: Colors.grey[300],
          color: barColor,
        ),
        const SizedBox(height: 8),
        Text(
          _message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
