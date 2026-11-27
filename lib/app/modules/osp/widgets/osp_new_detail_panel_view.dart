import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/surfaces.dart';
import '../osp_card_model.dart';
import 'osp_label_item_view.dart';
import 'osp_list_group_view.dart';
import 'osp_new_table_view.dart';
import 'osp_source_button_view.dart';
import 'osp_text_item_view.dart';

/// Bottom scrollable detail panel showing all formatted content of the selected card.
class OspNewDetailPanelView extends StatelessWidget {
  final OspCardModel card;
  final ScrollController scrollController;

  const OspNewDetailPanelView({
    super.key,
    required this.card,
    required this.scrollController,
  });

  Widget _buildFormatContent(OspFormatBlockModel block) {
    switch (block.type) {
      case OspFormatType.tbl:
        return OspNewTableView(entries: block.entries);
      case OspFormatType.txt:
        return OspTextItemView(entries: block.entries);
      case OspFormatType.lbl:
        return OspLabelItemView(entries: block.entries);
      case OspFormatType.lst:
        return OspListGroupView(entries: block.entries);
      case OspFormatType.unknown:
        return OspTextItemView(entries: block.entries);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bool isPartial = card.status.toLowerCase() == 'partial';
    final Color dividerColor = scheme.onSurface.withValues(alpha: 0.06);
    final Color borderColor = isPartial
        ? AppColors.amber.withValues(alpha: 0.45)
        : scheme.primary.withValues(alpha: 0.25);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: softShadow(context),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: Scrollbar(
          controller: scrollController,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: scrollController,
            primary: false,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  card.cardName,
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, thickness: 1, color: dividerColor),
                ),
                for (int i = 0; i < card.formats.length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1, thickness: 1, color: dividerColor),
                    ),
                  _buildFormatContent(card.formats[i]),
                  if (card.formats[i].sources.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OspSourceButtonView(sources: card.formats[i].sources),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
