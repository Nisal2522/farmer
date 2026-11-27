import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../osp_card_model.dart';
import 'osp_table_view.dart';

/// TBL format for split view mode: renders table row cards in a horizontal scroll strip.
class OspNewTableView extends StatelessWidget {
  final List<OspEntryModel> entries;

  const OspNewTableView({super.key, required this.entries});

  Widget _buildRowCard(
    BuildContext context,
    OspEntryModel entry,
    int index,
    double cardWidth,
  ) {
    final fields = entry.fields.entries.toList();
    if (fields.isEmpty) {
      return const SizedBox.shrink();
    }

    final scheme = Theme.of(context).colorScheme;
    final primary = fields.first;
    final secondary = fields.skip(1).toList();
    final Color borderColor = scheme.onSurface.withValues(alpha: 0.08);

    return Container(
      width: cardWidth,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 9),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatOspFieldKey(primary.key),
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        primary.value.isEmpty ? '-' : primary.value,
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: borderColor),
                  ),
                  child: Text(
                    '#${index + 1}',
                    style: TextStyle(
                      color: scheme.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (secondary.isNotEmpty)
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(11)),
                  border: Border(top: BorderSide(color: borderColor)),
                ),
                child: Column(
                  children: [
                    for (int i = 0; i < secondary.length; i++) ...[
                      if (i > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Divider(
                            height: 1,
                            thickness: 0.6,
                            color: scheme.onSurface.withValues(alpha: 0.06),
                          ),
                        ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              formatOspFieldKey(secondary[i].key),
                              style: TextStyle(
                                color: scheme.onSurfaceVariant,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                height: 1.35,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 3,
                            child: buildOspTableValue(context, secondary[i].value),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final double cardWidth = entries.length == 1
            ? constraints.maxWidth
            : math.min(280, constraints.maxWidth * 0.78);

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < entries.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  _buildRowCard(context, entries[i], i, cardWidth),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
