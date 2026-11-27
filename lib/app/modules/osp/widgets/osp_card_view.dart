import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/surfaces.dart';
import '../osp_card_model.dart';
import 'osp_label_item_view.dart';
import 'osp_list_group_view.dart';
import 'osp_source_button_view.dart';
import 'osp_table_view.dart';
import 'osp_text_item_view.dart';

/// Shared styling for OSP card header, body, and collapsed card.
class _OspCardStyle {
  static bool isPartial(OspCardModel card) => card.status.toLowerCase() == 'partial';

  static Color headerBg(OspCardModel card) => isPartial(card)
      ? AppColors.amber.withValues(alpha: 0.14)
      : AppColors.mint.withValues(alpha: 0.28);

  static Color borderColor(BuildContext context, OspCardModel card) => isPartial(card)
      ? AppColors.amber.withValues(alpha: 0.55)
      : Theme.of(context).colorScheme.primary.withValues(alpha: 0.3);

  static Color dividerColor(BuildContext context) =>
      Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06);
}

/// Header used both in collapsed [OspCardView] and pinned [SliverPersistentHeader].
class OspCardHeaderView extends StatelessWidget {
  final OspCardModel card;
  final bool isExpanded;
  final VoidCallback onToggle;

  const OspCardHeaderView({
    super.key,
    required this.card,
    required this.isExpanded,
    required this.onToggle,
  });

  static const TextStyle titleStyle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle summaryStyle = TextStyle(
    fontSize: 12.5,
    height: 1.4,
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Color borderColor = _OspCardStyle.borderColor(context, card);
    final BorderRadius radius = isExpanded
        ? const BorderRadius.vertical(top: Radius.circular(18))
        : BorderRadius.circular(18);

    final Widget headerContent = ClipRRect(
      borderRadius: radius,
      child: Container(
        // Opaque surface base so scrolling body content never bleeds through.
        color: scheme.surface,
        child: Material(
          color: _OspCardStyle.headerBg(card),
          child: InkWell(
            onTap: onToggle,
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            card.cardName,
                            style: titleStyle.copyWith(color: scheme.onSurface),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: scheme.onSurface,
                          size: 22,
                        ),
                      ],
                    ),
                    if (card.summary.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        card.summary,
                        style: summaryStyle.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (!isExpanded) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: borderColor, width: 1.2),
          boxShadow: softShadow(context),
        ),
        child: headerContent,
      );
    }

    return CustomPaint(
      foregroundPainter: _OspCardBorderPainter(
        color: borderColor,
        strokeWidth: 1.2,
        radius: 18,
        isTop: true,
        bottomDividerColor: _OspCardStyle.dividerColor(context),
      ),
      child: headerContent,
    );
  }
}

/// Expanded card body rendered below the pinned header.
class OspCardBodyView extends StatelessWidget {
  final OspCardModel card;

  const OspCardBodyView({super.key, required this.card});

  Widget _buildFormatContent(OspFormatBlockModel block) {
    switch (block.type) {
      case OspFormatType.tbl:
        return OspTableView(entries: block.entries);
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
    final Color borderColor = _OspCardStyle.borderColor(context, card);
    final Color dividerColor = _OspCardStyle.dividerColor(context);
    const BorderRadius radius = BorderRadius.vertical(bottom: Radius.circular(18));

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: softShadow(context),
      ),
      child: CustomPaint(
        foregroundPainter: _OspCardBorderPainter(
          color: borderColor,
          strokeWidth: 1.2,
          radius: 18,
          isTop: false,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Container(
            color: scheme.surface,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < card.formats.length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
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

/// Collapsed OSP card.
class OspCardView extends StatelessWidget {
  final OspCardModel card;
  final bool isExpanded;
  final VoidCallback onToggle;

  const OspCardView({
    super.key,
    required this.card,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OspCardHeaderView(
            card: card,
            isExpanded: isExpanded,
            onToggle: onToggle,
          ),
          if (isExpanded) OspCardBodyView(card: card),
        ],
      ),
    );
  }
}

/// Draws curved borders on only the top (header) or bottom (body) corners.
class _OspCardBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;
  final bool isTop;
  final Color? bottomDividerColor;

  _OspCardBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.radius,
    required this.isTop,
    this.bottomDividerColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double inset = strokeWidth / 2;
    final double left = inset;
    final double right = size.width - inset;
    final double top = inset;
    final double bottom = size.height - inset;
    final double r = radius - inset;

    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final Path path = Path();
    if (isTop) {
      path.moveTo(left, size.height);
      path.lineTo(left, top + r);
      path.arcToPoint(Offset(left + r, top), radius: Radius.circular(r));
      path.lineTo(right - r, top);
      path.arcToPoint(Offset(right, top + r), radius: Radius.circular(r));
      path.lineTo(right, size.height);
    } else {
      path.moveTo(left, 0);
      path.lineTo(left, bottom - r);
      path.arcToPoint(
        Offset(left + r, bottom),
        radius: Radius.circular(r),
        clockwise: false,
      );
      path.lineTo(right - r, bottom);
      path.arcToPoint(
        Offset(right, bottom - r),
        radius: Radius.circular(r),
        clockwise: false,
      );
      path.lineTo(right, 0);
    }
    canvas.drawPath(path, paint);

    if (isTop && bottomDividerColor != null) {
      final Paint dividerPaint = Paint()
        ..color = bottomDividerColor!
        ..strokeWidth = 1;
      canvas.drawLine(
        Offset(left, size.height - 0.5),
        Offset(right, size.height - 0.5),
        dividerPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OspCardBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.radius != radius ||
        oldDelegate.isTop != isTop ||
        oldDelegate.bottomDividerColor != bottomDividerColor;
  }
}
