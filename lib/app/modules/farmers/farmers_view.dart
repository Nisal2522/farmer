import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/surfaces.dart';
import '../../data/models/models.dart';
import 'farmers_controller.dart';

class FarmersView extends GetView<FarmersController> {
  const FarmersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: CustomScrollView(
          slivers: [
            PageHeader(title: 'Unit ${controller.unit.code}', subtitle: controller.project.name),
            SliverPersistentHeader(pinned: true, delegate: _SearchBarDelegate(controller)),
            Obx(() {
              if (controller.isLoading.value) {
                return const SliverFillRemaining(child: LoadingView());
              }
              final items = controller.visible;
              if (items.isEmpty) {
                return const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.person_search_outlined,
                    title: 'No farmers here',
                    message: 'Nothing matches this search or filter.',
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                sliver: SliverList.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) => GroupedTile(
                    index: i,
                    count: items.length,
                    onTap: () => controller.open(items[i]),
                    child: _FarmerRow(items[i]),
                  ).entrance(i, dy: 0.04),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _SearchBarDelegate extends SliverPersistentHeaderDelegate {
  _SearchBarDelegate(this.controller);

  final FarmersController controller;

  static const double _extent = 12 + 56 + 10 + _FilterBar.height + 10;

  @override
  double get minExtent => _extent;
  @override
  double get maxExtent => _extent;

  @override
  bool shouldRebuild(covariant _SearchBarDelegate old) => false;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Column(
        children: [
          TextField(
            onChanged: (v) => controller.query.value = v,
            decoration: InputDecoration(
              hintText: 'Search name or farmer code',
              prefixIcon: const Icon(Icons.search_rounded),
              fillColor: scheme.surface,
            ),
          ),
          const SizedBox(height: 10),
          _FilterBar(controller),
        ],
      ),
    );
  }
}

/// All filters at once, no "More" sheet: two rows of three outlined buttons,
/// each with its count, e.g. "All (25)". The selected one is filled green.
class _FilterBar extends StatelessWidget {
  const _FilterBar(this.controller);

  final FarmersController controller;

  static const _rows = [
    [FarmerFilter.all, FarmerFilter.isNew, FarmerFilter.changed],
    [FarmerFilter.audited, FarmerFilter.selected, FarmerFilter.samples],
  ];

  static const double rowHeight = 42;
  static const double gap = 6;

  /// Total height of the bar, used by the pinned header.
  static const double height = gap * 3 + rowHeight * 2;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Obx(() {
      final selected = controller.filter.value;
      return Container(
        height: height,
        padding: const EdgeInsets.all(gap),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: softShadow(context),
        ),
        child: Column(
          children: [
            for (final (r, row) in _rows.indexed) ...[
              if (r > 0) const SizedBox(height: gap),
              SizedBox(
                height: rowHeight,
                child: Row(
                  children: [
                    for (final (i, f) in row.indexed) ...[
                      if (i > 0) const SizedBox(width: gap),
                      _Segment(
                        label: '${f.label} (${controller.count(f)})',
                        selected: selected == f,
                        onTap: () => controller.filter.value = f,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: selected ? scheme.primary : scheme.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: selected ? scheme.primary : scheme.outlineVariant, width: 1.2),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: selected ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FarmerRow extends GetView<FarmersController> {
  const _FarmerRow(this.farmer);

  final Farmer farmer;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
      child: Row(
        children: [
          // Avatar with a ring that shows audit state at a glance.
          Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: farmer.isAudited ? const LinearGradient(colors: [AppColors.mint, AppColors.success]) : null,
              border: farmer.isAudited ? null : Border.all(color: scheme.outlineVariant, width: 2),
            ),
            child: CircleAvatar(
              radius: 21,
              backgroundColor: AppColors.fromString(farmer.name).withValues(alpha: 0.14),
              child: farmer.isAudited
                  ? const Icon(Icons.check_rounded, color: AppColors.success)
                  : Text(
                      Fmt.initials(farmer.name),
                      style: TextStyle(
                        color: AppColors.fromString(farmer.name),
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(farmer.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 2),
                Text(
                  '${farmer.code} · Plot ${farmer.plot} · ${farmer.totalAreaHa} ha',
                  style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                ),
                if (farmer.isNew || farmer.isChanged || farmer.hasSample) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (farmer.isNew) const StatusPill('New', color: AppColors.info, dense: true),
                      if (farmer.isChanged)
                        StatusPill('${farmer.changedFieldCount} changes', color: AppColors.warning, dense: true),
                      if (farmer.hasSample)
                        const StatusPill('Sampled', color: AppColors.coral, icon: Icons.science_outlined, dense: true),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // Red star in a soft red circle: filled when selected, outline when not.
          IconButton(
            onPressed: () => controller.toggleStar(farmer),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.danger.withValues(alpha: farmer.isSelected ? 0.10 : 0.05),
              fixedSize: const Size(36, 36),
              minimumSize: const Size(36, 36),
              padding: EdgeInsets.zero,
            ),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: Icon(
                farmer.isSelected ? Icons.star_rounded : Icons.star_outline_rounded,
                key: ValueKey(farmer.isSelected),
                size: 22,
                color: farmer.isSelected ? AppColors.danger : AppColors.danger.withValues(alpha: 0.55),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
