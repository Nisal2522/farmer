import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/surfaces.dart';
import '../../data/models/models.dart';
import 'sample_form_controller.dart';

/// Add sample form: Product, Sampling details, Sampling map, and Seal numbers
/// with QR scan and photos, styled as section cards with live status tags.
class SampleFormView extends GetView<SampleFormController> {
  const SampleFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      extendBody: true,
      body: AmbientBackground(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: CustomScrollView(
            slivers: [
              PageHeader(
                title: 'New sample',
                subtitle: '${controller.subject.name} · ${controller.subject.subtitle}',
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
                sliver: SliverList.list(
                  children: [
                    _ProductSectionCard(controller: controller),
                    const SizedBox(height: 14),
                    _DetailsSectionCard(controller: controller),
                    const SizedBox(height: 14),
                    _MapSectionCard(controller: controller),
                    const SizedBox(height: 14),
                    _SealsSectionCard(controller: controller),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: Obx(
          () => GradientButton(
            label: 'Save sample',
            icon: Icons.check_rounded,
            loading: controller.isSaving.value,
            onPressed: controller.save,
          ),
        ),
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
    );
  }
}

// -----------------------------------------------------------------------------
// Product section

class _ProductSectionCard extends StatelessWidget {
  const _ProductSectionCard({required this.controller});

  final SampleFormController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _SectionCard(
      iconData: Icons.inventory_2_rounded,
      title: 'Product',
      trailing: ListenableBuilder(
        listenable: controller.productCtrl,
        builder: (context, _) {
          final filled = controller.productCtrl.text.trim().isNotEmpty;
          return _StatusTag(
            title: filled ? 'Done' : 'Required',
            color: filled ? scheme.primary : AppColors.danger,
            showCheck: filled,
          );
        },
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldTitle(title: 'Name of product', isRequired: true),
          TextField(
            controller: controller.productCtrl,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              hintText: 'Product, e.g. Pepper leaves',
              prefixIcon: const Icon(Icons.eco_outlined),
              fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
            ),
          ),
          if (controller.subject.products.length > 1) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final p in controller.subject.products)
                  ActionChip(
                    avatar: const Icon(Icons.add_rounded, size: 16),
                    label: Text(p),
                    onPressed: () => controller.productCtrl.text = p,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Sampling details section

class _DetailsSectionCard extends StatelessWidget {
  const _DetailsSectionCard({required this.controller});

  final SampleFormController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _SectionCard(
      iconData: Icons.description_rounded,
      title: 'Sampling details',
      trailing: Obx(() {
        final filled = [
          controller.reason.value != null,
          controller.location.value != null,
          controller.cropStatus.value != null,
        ].where((v) => v).length;
        final done = filled == 3;
        return _StatusTag(
          title: done ? 'Done' : '$filled/3 filled',
          color: done ? scheme.primary : scheme.onSurfaceVariant,
          showCheck: done,
        );
      }),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _FieldTitle(title: 'Reason for sampling', isRequired: true),
          _Choices(options: controller.reasons, selected: controller.reason),
          const SizedBox(height: 16),
          const _FieldTitle(title: 'Sampling location', isRequired: true),
          _Choices(options: controller.locations, selected: controller.location),
          Obx(
            () => controller.location.value == 'Other'
                ? Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: TextField(
                      controller: controller.otherLocationCtrl,
                      decoration: InputDecoration(
                        hintText: 'Describe the location',
                        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          const _FieldTitle(title: 'Crop status', isRequired: true),
          _Choices(options: controller.cropStatuses, selected: controller.cropStatus),
          const SizedBox(height: 16),
          const _FieldTitle(title: 'Sampling technique (optional)'),
          TextField(
            controller: controller.techniqueCtrl,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Tools used, how the composite sample was mixed…',
              fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Sampling map section

class _MapSectionCard extends StatelessWidget {
  const _MapSectionCard({required this.controller});

  final SampleFormController controller;

  void _previewMap(BuildContext context, Uint8List bytes) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: InteractiveViewer(child: Image.memory(bytes, fit: BoxFit.contain)),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _SectionCard(
      iconData: Icons.map_rounded,
      title: 'Sampling map',
      trailing: Obx(() {
        final hasMap = controller.mapPng.value != null;
        return _StatusTag(
          title: hasMap ? 'Done' : 'Optional',
          color: hasMap ? scheme.primary : scheme.onSurfaceVariant,
          showCheck: hasMap,
        );
      }),
      child: Obx(() {
        final png = controller.mapPng.value;
        if (png == null) {
          return Material(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: controller.drawMap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.draw_rounded, size: 28, color: scheme.primary),
                    const SizedBox(height: 8),
                    Text(
                      'Draw sampling map',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: scheme.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Mark the buffer zone and sampling points',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _previewMap(context, png),
                child: SizedBox(
                  height: 150,
                  child: Image.memory(png, fit: BoxFit.contain),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _MapActionPill(
                  iconData: Icons.visibility_rounded,
                  title: 'View',
                  color: scheme.primary,
                  onTap: () => _previewMap(context, png),
                ),
                _MapActionPill(
                  iconData: Icons.edit_rounded,
                  title: 'Edit',
                  color: scheme.primary,
                  onTap: controller.drawMap,
                ),
                _MapActionPill(
                  iconData: Icons.delete_outline_rounded,
                  title: 'Remove',
                  color: AppColors.danger,
                  onTap: () => controller.mapPng.value = null,
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

// -----------------------------------------------------------------------------
// Seal numbers section

class _SealsSectionCard extends StatelessWidget {
  const _SealsSectionCard({required this.controller});

  final SampleFormController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final kinds = SampleKind.values;

    return _SectionCard(
      iconData: Icons.qr_code_2_rounded,
      title: 'Seal numbers',
      trailing: ListenableBuilder(
        listenable: Listenable.merge(controller.sealCtrls.values.toList()),
        builder: (context, _) {
          final hasAny = controller.sealCtrls.values.any((c) => c.text.trim().isNotEmpty);
          return _StatusTag(
            title: hasAny ? 'Done' : 'Required',
            color: hasAny ? scheme.primary : AppColors.danger,
            showCheck: hasAny,
          );
        },
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'One per equally split part. Scan the seal QR or type it in.',
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _SealTile(kind: kinds[0], controller: controller)),
              const SizedBox(width: 10),
              Expanded(child: _SealTile(kind: kinds[1], controller: controller)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _SealTile(kind: kinds[2], controller: controller)),
              const SizedBox(width: 10),
              Expanded(child: _SealTile(kind: kinds[3], controller: controller)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SealTile extends StatelessWidget {
  const _SealTile({required this.kind, required this.controller});

  final SampleKind kind;
  final SampleFormController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sealCtrl = controller.sealCtrls[kind]!;

    return Obx(() {
      final photoPath = controller.sealImages[kind];
      final hasPhoto = photoPath != null;

      return ListenableBuilder(
        listenable: sealCtrl,
        builder: (context, child) {
          final isDone = sealCtrl.text.trim().isNotEmpty && hasPhoto;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDone
                  ? AppColors.mint.withValues(alpha: 0.25)
                  : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDone ? scheme.primary.withValues(alpha: 0.4) : Colors.transparent,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        kind.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (isDone)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Icon(Icons.check_circle_rounded, size: 18, color: scheme.primary),
                      ),
                    Material(
                      color: scheme.surface,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => controller.scanSeal(kind),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(Icons.qr_code_scanner_rounded, size: 18, color: scheme.primary),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: sealCtrl,
                    enableSuggestions: true,
                    textInputAction: TextInputAction.next,
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      fillColor: Colors.transparent,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      hintText: 'Seal no.',
                      hintStyle: TextStyle(
                        color: scheme.onSurface.withValues(alpha: 0.35),
                        fontWeight: FontWeight.normal,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Material(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => controller.pickSealImage(kind),
                    child: SizedBox(
                      height: 120,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (hasPhoto)
                            LocalImage(photoPath)
                          else
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo_outlined, size: 26, color: scheme.primary),
                                const SizedBox(height: 6),
                                Text(
                                  'Add photo',
                                  style: TextStyle(
                                    color: scheme.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          if (hasPhoto)
                            Positioned(
                              right: 6,
                              bottom: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.photo_camera_rounded, size: 12, color: Colors.white),
                                    SizedBox(width: 4),
                                    Text(
                                      'Retake',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }
}

// -----------------------------------------------------------------------------
// Shared UI helpers

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.iconData,
    required this.title,
    required this.child,
    this.trailing,
  });

  final IconData iconData;
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: softShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(iconData, color: scheme.primary, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _StatusTag extends StatelessWidget {
  const _StatusTag({
    required this.title,
    required this.color,
    this.showCheck = false,
  });

  final String title;
  final Color color;
  final bool showCheck;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showCheck) ...[
            Icon(Icons.check_rounded, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            title,
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _FieldTitle extends StatelessWidget {
  const _FieldTitle({required this.title, this.isRequired = false});

  final String title;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text.rich(
        TextSpan(
          text: title,
          children: [
            if (isRequired)
              const TextSpan(
                text: ' *',
                style: TextStyle(color: AppColors.danger),
              ),
          ],
        ),
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 13,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({required this.options, required this.selected});

  final List<String> options;
  final RxnString selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Obx(
      () => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final o in options)
            GestureDetector(
              onTap: () => selected.value = o,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: selected.value == o
                      ? scheme.primary
                      : scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selected.value == o) ...[
                      const Icon(Icons.check_rounded, size: 16, color: Colors.white),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      o,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: selected.value == o ? Colors.white : scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MapActionPill extends StatelessWidget {
  const _MapActionPill({
    required this.iconData,
    required this.title,
    required this.color,
    required this.onTap,
  });

  final IconData iconData;
  final String title;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(iconData, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
