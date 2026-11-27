import 'package:flutter/material.dart';

import '../../../core/widgets/surfaces.dart';

/// Note option card with an icon, title, message and a switch, tinted with [color] when on.
class NoteSwitchCardView extends StatelessWidget {
  final IconData iconData;
  final String title;
  final String message;
  final Color color;
  final bool value;
  final ValueSetter<bool> onChanged;

  const NoteSwitchCardView({
    super.key,
    required this.iconData,
    required this.title,
    required this.message,
    required this.color,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: value
            ? Color.alphaBlend(color.withValues(alpha: 0.08), scheme.surface)
            : scheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: value ? color.withValues(alpha: 0.4) : Colors.transparent,
        ),
        boxShadow: softShadow(context),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(iconData, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: Colors.white,
            activeTrackColor: color,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
