import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/widgets/page_header.dart';
import '../../core/widgets/surfaces.dart';
import '../shell/shell_view.dart';
import 'osp_card_model.dart';
import 'osp_controller.dart';
import 'widgets/osp_card_view.dart';
import 'widgets/osp_new_detail_panel_view.dart';
import 'widgets/osp_new_top_card_view.dart';

class OspView extends StatefulWidget {
  const OspView({super.key});

  @override
  State<OspView> createState() => _OspViewState();
}

class _OspViewState extends State<OspView> {
  final OspController _ospController = Get.find<OspController>();
  final ScrollController _horizontalScrollController = ScrollController();
  final ScrollController _detailScrollController = ScrollController();

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    _detailScrollController.dispose();
    super.dispose();
  }

  Widget _buildStatusFilterBar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final statuses = _ospController.availableStatuses;
    final selected = _ospController.selectedStatusFilter.value;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      child: Row(
        children: [
          for (int i = 0; i < statuses.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            ChoiceChip(
              label: Text(statuses[i]),
              selected: selected == statuses[i],
              onSelected: (_) => _ospController.setStatusFilter(statuses[i]),
              selectedColor: scheme.primary,
              backgroundColor: scheme.surface,
              side: BorderSide(
                color: selected == statuses[i]
                    ? scheme.primary
                    : scheme.onSurface.withValues(alpha: 0.08),
              ),
              labelStyle: TextStyle(
                color: selected == statuses[i] ? scheme.onPrimary : scheme.onSurface,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildViewModeButton(BuildContext context, bool isSplitView) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: IconButton(
        tooltip: isSplitView ? 'Switch to list view' : 'Switch to split view',
        onPressed: _ospController.toggleViewMode,
        icon: Icon(
          isSplitView ? Icons.view_agenda_outlined : Icons.view_carousel_outlined,
          color: scheme.primary,
        ),
      ),
    );
  }

  double _measureHeaderHeight(BuildContext context, OspCardModel card) {
    final double cardWidth = MediaQuery.sizeOf(context).width - 32;
    // Inner horizontal padding (14*2).
    final double contentWidth = math.max(120, cardWidth - 28);
    // Title row leaves 28px for gap + chevron icon.
    final double titleWidth = math.max(80, contentWidth - 28);
    final TextScaler textScaler = MediaQuery.textScalerOf(context);
    final TextStyle baseStyle =
        Theme.of(context).textTheme.bodyMedium ?? DefaultTextStyle.of(context).style;

    final titlePainter = TextPainter(
      text: TextSpan(
        text: card.cardName,
        style: baseStyle.merge(OspCardHeaderView.titleStyle),
      ),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout(maxWidth: titleWidth);

    final double titleRowHeight = math.max(22, titlePainter.height);

    double summaryHeight = 0;
    if (card.summary.isNotEmpty) {
      final summaryPainter = TextPainter(
        text: TextSpan(
          text: card.summary,
          style: baseStyle.merge(OspCardHeaderView.summaryStyle),
        ),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
      )..layout(maxWidth: contentWidth);
      summaryHeight = 6 + summaryPainter.height;
    }

    // Vertical padding (12 + 10) + font-metrics/rounding buffer.
    return (22 + titleRowHeight + summaryHeight + 6).ceilToDouble();
  }

  Widget _buildCardSliver(BuildContext context, OspCardModel card) {
    final bool isExpanded = _ospController.isExpanded(card.index);

    if (!isExpanded) {
      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverToBoxAdapter(
          child: OspCardView(
            card: card,
            isExpanded: false,
            onToggle: () => _ospController.toggleCard(card.index),
          ),
        ),
      );
    }

    final double headerHeight = _measureHeaderHeight(context, card);

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: _OspCardHeaderDelegate(
              card: card,
              height: headerHeight,
              onToggle: () => _ospController.toggleCard(card.index),
            ),
          ),
          SliverToBoxAdapter(child: OspCardBodyView(card: card)),
        ],
      ),
    );
  }

  Widget _buildListLayout(
    BuildContext context,
    List<OspCardModel> cards,
    bool allExpanded,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return CustomScrollView(
      slivers: [
        PageHeader(
          title: 'OSP View',
          subtitle: _ospController.sectionName,
          subtitleSize: 15,
          subtitleMaxLines: 2,
          actions: [
            if (cards.isNotEmpty)
              IconButton(
                tooltip: allExpanded ? 'Collapse all' : 'Expand all',
                onPressed: _ospController.toggleExpandAll,
                icon: Icon(
                  allExpanded ? Icons.unfold_less_rounded : Icons.unfold_more_rounded,
                  color: scheme.onSurface,
                ),
              ),
            _buildViewModeButton(context, false),
          ],
        ),
        if (_ospController.availableStatuses.length > 1)
          SliverToBoxAdapter(child: _buildStatusFilterBar(context)),
        if (cards.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              child: Center(
                child: Text(
                  'No OSP sections found.',
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          )
        else
          for (final card in cards) _buildCardSliver(context, card),
        const SliverPadding(
          padding: EdgeInsets.only(bottom: ShellView.bottomInset),
        ),
      ],
    );
  }

  Widget _buildSplitLayout(BuildContext context, List<OspCardModel> cards) {
    final scheme = Theme.of(context).colorScheme;
    final OspCardModel? selectedCard = _ospController.selectedCard;
    final double cardWidth = math.min(
      320,
      MediaQuery.sizeOf(context).width * 0.72,
    );

    return Column(
      children: [
        AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 82,
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'OSP View',
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _ospController.sectionName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          actions: [_buildViewModeButton(context, true)],
        ),
        if (cards.isEmpty || selectedCard == null)
          Expanded(
            child: Center(
              child: Text(
                'No OSP sections found.',
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          )
        else ...[
          Container(
            color: scheme.surface.withValues(alpha: 0.65),
            padding: const EdgeInsets.only(top: 8, bottom: 10),
            child: SizedBox(
              height: 158,
              child: Scrollbar(
                controller: _horizontalScrollController,
                thumbVisibility: true,
                child: ListView.separated(
                  controller: _horizontalScrollController,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                  itemCount: cards.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final card = cards[index];
                    return OspNewTopCardView(
                      card: card,
                      width: cardWidth,
                      isSelected: selectedCard.index == card.index,
                      onTap: () {
                        _ospController.selectCard(card.index);
                        if (_detailScrollController.hasClients) {
                          _detailScrollController.jumpTo(0);
                        }
                      },
                    );
                  },
                ),
              ),
            ),
          ),
          Expanded(
            child: OspNewDetailPanelView(
              card: selectedCard,
              scrollController: _detailScrollController,
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AmbientBackground(
        child: Obx(() {
          final cards = _ospController.filteredCards;
          final allExpanded = _ospController.areAllExpanded;

          return SafeArea(
            top: false,
            child: _ospController.isSplitView.value
                ? _buildSplitLayout(context, cards)
                : _buildListLayout(context, cards, allExpanded),
          );
        }),
      ),
    );
  }
}

class _OspCardHeaderDelegate extends SliverPersistentHeaderDelegate {
  final OspCardModel card;
  final double height;
  final VoidCallback onToggle;

  _OspCardHeaderDelegate({
    required this.card,
    required this.height,
    required this.onToggle,
  });

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(
      height: height,
      child: OspCardHeaderView(
        card: card,
        isExpanded: true,
        onToggle: onToggle,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _OspCardHeaderDelegate oldDelegate) {
    return oldDelegate.card != card || oldDelegate.height != height;
  }
}
