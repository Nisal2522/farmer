import 'package:flutter/material.dart';

import '../osp_card_model.dart';

/// LST format: dot point(key) and answer(value), grouped by matching keys.
class OspListGroupView extends StatelessWidget {
  final List<OspEntryModel> entries;

  const OspListGroupView({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<String>>{};

    for (final entry in entries) {
      for (final field in entry.fields.entries) {
        grouped.putIfAbsent(field.key, () => []).add(field.value);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int g = 0; g < grouped.entries.length; g++) ...[
          if (g > 0) const SizedBox(height: 10),
          _buildGroup(
            context,
            grouped.entries.elementAt(g).key,
            grouped.entries.elementAt(g).value,
          ),
        ],
      ],
    );
  }

  Widget _buildGroup(BuildContext context, String key, List<String> values) {
    final scheme = Theme.of(context).colorScheme;
    final bool showHeading = key.toLowerCase() != 'headline';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeading) ...[
          Text(
            key,
            style: TextStyle(
              color: scheme.primary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
        ],
        for (int i = 0; i < values.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i < values.length - 1 ? 6 : 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 8),
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    values[i],
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
