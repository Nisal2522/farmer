import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/surfaces.dart';
import '../../data/models/models.dart';
import 'farmer_changes_controller.dart';

/// Previous vs current values for the fixed audit fields:
/// one "Basic Details" card and one "Crop Details" card.
class FarmerChangesView extends GetView<FarmerChangesController> {
  const FarmerChangesView({super.key});

  @override
  Widget build(BuildContext context) {
    final f = controller.farmer;
    final basic = controller.basic;
    final crops = controller.crops;
    return Scaffold(
      body: AmbientBackground(
        child: CustomScrollView(
          slivers: [
            PageHeader(
              title: 'Changes',
              subtitle:
                  '${f.changedFieldCount == 0 ? 'No changes' : '${f.changedFieldCount} changed'} since last audit · ${f.name}',
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              sliver: SliverList.list(
                children: [
                  _CompareCard(
                    title: 'Basic Details',
                    icon: Icons.landscape_rounded,
                    fields: basic,
                    rows: [for (final c in basic) _ChangeRow(c)],
                  ).entrance(0),
                  const SizedBox(height: 16),
                  _CompareCard(
                    title: 'Crop Details',
                    icon: Icons.spa_rounded,
                    fields: [for (final list in crops.values) ...list],
                    rows: [
                      for (final entry in crops.entries) ...[
                        _CropBand(entry.key),
                        for (final c in entry.value) _ChangeRow(c),
                      ],
                    ],
                  ).entrance(1),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Shared column widths so the column labels line up with every row.
const double _prevWidth = 86;
const double _currWidth = 86;
const double _gap = 8;
const double _side = 12;
const _tabular = [FontFeature.tabularFigures()];

/// Formats a raw value: numbers get thousands separators and the given number
/// of decimals, so previous and current line up (100 / 3,500.0).
String _formatValue(String raw, {int? decimals}) {
  final n = num.tryParse(raw);
  if (n == null) return raw;
  final d = decimals ?? _decimalsOf(raw);
  final fmt = NumberFormat.decimalPattern()
    ..minimumFractionDigits = d
    ..maximumFractionDigits = d;
  return fmt.format(n);
}

int _decimalsOf(String raw) => raw.contains('.') ? raw.split('.').last.length : 0;

/// Colour and arrow for a change: green up, red down, amber for text changes.
(Color, IconData) _tone(FieldChange c) => switch (c.direction) {
  1 => (AppColors.success, Icons.arrow_upward_rounded),
  -1 => (AppColors.danger, Icons.arrow_downward_rounded),
  _ => (AppColors.amberDeep, Icons.sync_alt_rounded),
};

/// White card: icon + title + "n changed" chip, then a bordered table with a
/// FIELD / PREVIOUS / CURRENT header row.
class _CompareCard extends StatelessWidget {
  const _CompareCard({required this.title, required this.icon, required this.fields, required this.rows});

  final String title;
  final IconData icon;
  final List<FieldChange> fields;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final changed = fields.where((c) => c.isChanged).length;
    final band = TextStyle(
      color: scheme.onSurfaceVariant,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.8,
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: softShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(icon, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  changed == 0 ? 'No changes' : '$changed changed',
                  style: TextStyle(color: scheme.primary, fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: scheme.onSurface.withValues(alpha: 0.04),
                  padding: const EdgeInsets.symmetric(horizontal: _side, vertical: 9),
                  child: Row(
                    children: [
                      Expanded(child: Text('FIELD', style: band)),
                      SizedBox(
                        width: _prevWidth,
                        child: Text('PREVIOUS', textAlign: TextAlign.right, style: band),
                      ),
                      const SizedBox(width: _gap),
                      SizedBox(
                        width: _currWidth,
                        child: Text(
                          'CURRENT',
                          textAlign: TextAlign.right,
                          style: band.copyWith(color: scheme.primary, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
                ...rows,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-width dark green band with the crop name, starting each crop's rows.
class _CropBand extends StatelessWidget {
  const _CropBand(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.symmetric(horizontal: _side, vertical: 9),
      child: Row(
        children: [
          Icon(Icons.eco_rounded, size: 15, color: Colors.white.withValues(alpha: 0.8)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

/// One field. Changed rows get a tinted background, a coloured bar on the
/// left, an arrow next to the previous value and the difference under the
/// current value. Unchanged rows stay plain.
class _ChangeRow extends StatelessWidget {
  const _ChangeRow(this.change);

  final FieldChange change;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final changed = change.isChanged;
    final (color, icon) = _tone(change);

    final a = num.tryParse(change.previous);
    final b = num.tryParse(change.current);
    final numeric = a != null && b != null;
    // Show both values with the same number of decimals so they line up.
    final decimals = numeric
        ? [_decimalsOf(change.previous), _decimalsOf(change.current)].reduce((x, y) => x > y ? x : y)
        : null;
    String? delta;
    if (changed) {
      delta = numeric
          ? '${b - a > 0 ? '+' : '−'}${_formatValue((b - a).abs().toString(), decimals: decimals)}'
          : 'Updated';
    }

    return Container(
      decoration: BoxDecoration(
        color: changed ? color.withValues(alpha: 0.07) : null,
        border: Border(
          left: BorderSide(color: changed ? color : Colors.transparent, width: 3),
          bottom: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(_side - 3, 11, _side, 11),
      child: Row(
        children: [
          Expanded(
            child: Text(
              change.label,
              style: TextStyle(
                color: scheme.onSurface,
                fontWeight: changed ? FontWeight.w800 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
          SizedBox(
            width: _prevWidth,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      _formatValue(change.previous, decimals: decimals),
                      style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13.5, fontFeatures: _tabular),
                    ),
                  ),
                ),
                if (changed) Icon(icon, size: 14, color: color),
              ],
            ),
          ),
          const SizedBox(width: _gap),
          SizedBox(
            width: _currWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _formatValue(change.current, decimals: decimals),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: changed ? color : scheme.onSurface,
                      fontFeatures: _tabular,
                    ),
                  ),
                ),
                if (delta != null)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      delta,
                      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700, fontFeatures: _tabular),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
