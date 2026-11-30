import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Green voice typing button, red with stop while it is listening.
class NoteSpeakButtonView extends StatelessWidget {
  final bool isListening;
  final VoidCallback onTapped;

  const NoteSpeakButtonView({
    super.key,
    required this.isListening,
    required this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Color color = isListening ? AppColors.danger : scheme.primary;

    return Material(
      color: color,
      shape: const StadiumBorder(),
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.3),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTapped,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isListening ? Icons.stop_rounded : Icons.mic_rounded,
                size: 18,
                color: Colors.white,
              ),
              const SizedBox(width: 6),
              Text(
                isListening ? 'Stop' : 'Speak',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
