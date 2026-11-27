import 'package:flutter/material.dart';

import '../osp_card_model.dart';

/// TXT format: title(key) and text(value).
class OspTextItemView extends StatelessWidget {
  final List<OspEntryModel> entries;

  const OspTextItemView({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < entries.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          for (final field in entries[i].fields.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    field.key,
                    style: TextStyle(
                      color: scheme.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    field.value,
                    style: TextStyle(
                      color: field.value.toLowerCase() == 'not stated in osp'
                          ? scheme.onSurfaceVariant.withValues(alpha: 0.75)
                          : scheme.onSurfaceVariant,
                      fontSize: 13,
                      fontStyle: field.value.toLowerCase() == 'not stated in osp'
                          ? FontStyle.italic
                          : FontStyle.normal,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
