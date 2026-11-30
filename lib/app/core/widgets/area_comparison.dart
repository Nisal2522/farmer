import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// How close the mapped land is to the size in the farmer list.
enum AreaMatch { matches, check, differs }

/// Compares the area marked on the map with the registered (farmer list) size.
///
/// No certification standard we found fixes a tolerance for this, so the
/// limits are kept here in one place: within [okPct] counts as a match,
/// up to [checkPct] needs a second look, beyond that it clearly differs.
/// Confirm the numbers with the certification team and change them here.
class AreaCheck {
  const AreaCheck({required this.mappedHa, required this.registeredHa});

  static const double okPct = 5;
  static const double checkPct = 10;

  final double mappedHa;
  final double registeredHa;

  double get diffHa => mappedHa - registeredHa;
  double get pct => registeredHa == 0 ? 0 : diffHa / registeredHa * 100;

  AreaMatch get match => pct.abs() <= okPct
      ? AreaMatch.matches
      : pct.abs() <= checkPct
      ? AreaMatch.check
      : AreaMatch.differs;

  Color get color => switch (match) {
    AreaMatch.matches => AppColors.success,
    AreaMatch.check => AppColors.amberDeep,
    AreaMatch.differs => AppColors.danger,
  };

  IconData get icon => switch (match) {
    AreaMatch.matches => Icons.check_circle_rounded,
    AreaMatch.check => Icons.info_rounded,
    AreaMatch.differs => Icons.warning_rounded,
  };

  String get title => switch (match) {
    AreaMatch.matches => 'Matches farmer list',
    AreaMatch.check => 'Small difference',
    AreaMatch.differs => 'Differs from farmer list',
  };

  /// "+0.05 ha · +3%" (or "Same size" when equal to two decimals).
  String get diffLabel {
    if (diffHa.abs() < 0.005) return 'Same size';
    final sign = diffHa > 0 ? '+' : '−';
    return '$sign${diffHa.abs().toStringAsFixed(2)} ha · $sign${pct.abs().toStringAsFixed(0)}%';
  }
}

/// Farmer list size next to the mapped size, with a coloured match status.
/// [compact] is the one-line version for the map editor panel.
class AreaComparison extends StatelessWidget {
  const AreaComparison({super.key, required this.check, this.compact = false});

  final AreaCheck check;
  final bool compact;

  @override
  Widget build(BuildContext context) => compact ? _compact(context) : _full(context);

  Widget _status({double size = 12}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: check.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(check.icon, size: size + 2, color: check.color),
        const SizedBox(width: 4),
        Text(
          check.diffLabel,
          style: TextStyle(color: check.color, fontSize: size, fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );

  Widget _compact(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Flexible(
          child: Text(
            'Farmer list ${check.registeredHa.toStringAsFixed(2)} ha',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 8),
        _status(size: 11.5),
      ],
    );
  }

  Widget _full(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget value(String label, double ha, {Color? color}) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${ha.toStringAsFixed(2)} ha',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color ?? scheme.onSurface),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: check.color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: check.color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              value('FARMER LIST', check.registeredHa),
              value('MAPPED', check.mappedHa, color: check.color),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(check.icon, size: 16, color: check.color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  check.title,
                  style: TextStyle(color: check.color, fontWeight: FontWeight.w800, fontSize: 13),
                ),
              ),
              Text(
                check.diffLabel,
                style: TextStyle(color: check.color, fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
