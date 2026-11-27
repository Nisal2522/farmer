import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../osp_card_model.dart';

/// Shared helpers for rendering OSP table row cards.
String formatOspFieldKey(String key) {
  if (key.isEmpty) return key;
  return key[0].toUpperCase() + key.substring(1);
}

Widget buildOspTableValue(BuildContext context, String rawValue) {
  final scheme = Theme.of(context).colorScheme;
  final String trimmed = rawValue.trim();
  final String lower = trimmed.toLowerCase();

  if (lower == 'true' || lower == 'false') {
    final bool isTrue = lower == 'true';
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: isTrue
              ? AppColors.mint.withValues(alpha: 0.25)
              : scheme.onSurface.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isTrue ? Icons.check_rounded : Icons.close_rounded,
              size: 13,
              color: isTrue ? scheme.primary : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Text(
              isTrue ? 'Yes' : 'No',
              style: TextStyle(
                color: isTrue ? scheme.primary : scheme.onSurfaceVariant,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  final bool isNotStated = lower == 'not stated in osp';

  return Text(
    trimmed.isEmpty ? '-' : trimmed,
    style: TextStyle(
      color: isNotStated
          ? scheme.onSurfaceVariant.withValues(alpha: 0.75)
          : scheme.onSurface,
      fontSize: 12.5,
      fontWeight: isNotStated ? FontWeight.normal : FontWeight.w500,
      fontStyle: isNotStated ? FontStyle.italic : FontStyle.normal,
      height: 1.35,
    ),
  );
}

/// TBL format: renders each table row as a clean, scannable mobile card
/// with zero horizontal scrolling.
class OspTableView extends StatelessWidget {
  final List<OspEntryModel> entries;

  const OspTableView({super.key, required this.entries});

  Widget _buildRowCard(BuildContext context, OspEntryModel entry, int index) {
    final fields = entry.fields.entries.toList();
    if (fields.isEmpty) {
      return const SizedBox.shrink();
    }

    final scheme = Theme.of(context).colorScheme;
    final primary = fields.first;
    final secondary = fields.skip(1).toList();
    final Color borderColor = scheme.onSurface.withValues(alpha: 0.08);

    return Container(
      width: double.infinity,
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
            Container(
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
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < entries.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _buildRowCard(context, entries[i], i),
        ],
      ],
    );
  }
}
