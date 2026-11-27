import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/surfaces.dart';
import '../osp_card_model.dart';

/// Card item inside the fixed horizontal strip in split view mode.
class OspNewTopCardView extends StatelessWidget {
  final OspCardModel card;
  final bool isSelected;
  final double width;
  final VoidCallback onTap;

  const OspNewTopCardView({
    super.key,
    required this.card,
    required this.isSelected,
    required this.width,
    required this.onTap,
  });

  bool get _isPartial => card.status.toLowerCase() == 'partial';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Color statusAccent = _isPartial ? AppColors.amber : scheme.primary;

    final Color bgColor = isSelected
        ? (_isPartial
              ? AppColors.amber.withValues(alpha: 0.16)
              : AppColors.mint.withValues(alpha: 0.25))
        : scheme.surface;

    final Color borderColor = isSelected
        ? statusAccent
        : (_isPartial
              ? AppColors.amber.withValues(alpha: 0.4)
              : scheme.onSurface.withValues(alpha: 0.08));

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: width,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
          width: isSelected ? 1.8 : 1.0,
        ),
        boxShadow: isSelected ? softShadow(context) : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(top: 5, right: 8),
                      decoration: BoxDecoration(
                        color: statusAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        card.cardName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
                if (card.summary.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Expanded(
                    child: Text(
                      card.summary,
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
