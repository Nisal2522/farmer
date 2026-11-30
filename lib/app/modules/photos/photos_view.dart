import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/widgets/common.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/photo_picker.dart';
import '../../core/widgets/surfaces.dart';
import '../../data/models/models.dart';
import 'photos_controller.dart';

class PhotosView extends GetView<PhotosController> {
  const PhotosView({super.key});

  @override
  Widget build(BuildContext context) {
    final isFarmer = controller.subject.type == UnitType.production;
    return isFarmer ? const _FarmerPhotoSlots() : const _EvidenceView();
  }
}

/// Farmer field photos: a grid of photo slots. Empty slots say
/// "Field photo · Tap to add"; filled slots show the photo (tap to view).
class _FarmerPhotoSlots extends GetView<PhotosController> {
  const _FarmerPhotoSlots();

  /// Always show at least this many slots, plus one empty slot after the
  /// last photo so there is always room to add another.
  static const _minSlots = 10;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AmbientBackground(
        child: Obx(() {
          final photos = controller.of(PhotoKind.field);
          final slots = math.max(_minSlots, photos.length + 1);
          return CustomScrollView(
            slivers: [
              PageHeader(
                title: 'Field photos',
                subtitle: '${controller.subject.name} · ${controller.subject.subtitle}',
              ),
              if (controller.isLoading.value)
                const SliverFillRemaining(child: LoadingView())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  sliver: SliverGrid.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.05,
                    ),
                    itemCount: slots,
                    itemBuilder: (_, i) => i < photos.length
                        ? _FilledSlot(photos[i])
                        : _EmptySlot(onTap: () => controller.add(PhotoKind.field)),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Raised(
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: scheme.primary.withValues(alpha: 0.08), shape: BoxShape.circle),
                child: Icon(Icons.add_a_photo_outlined, color: scheme.primary, size: 26),
              ),
              const SizedBox(height: 12),
              const Text('Field photo', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_circle_outline_rounded, size: 13, color: scheme.outline),
                  const SizedBox(width: 4),
                  Text('Tap to add', style: TextStyle(fontSize: 12, color: scheme.outline)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lifts a photo slot off the page: a close contact shadow plus a wider soft
/// one, a bit stronger than the default cards.
class _Raised extends StatelessWidget {
  const _Raised({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: dark
            ? const []
            : [
                BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 4, offset: const Offset(0, 2)),
                BoxShadow(
                  color: const Color(0xFF0E3B28).withValues(alpha: 0.12),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: child,
    );
  }
}

class _FilledSlot extends StatelessWidget {
  const _FilledSlot(this.photo);

  final FieldPhoto photo;

  @override
  Widget build(BuildContext context) {
    return _Raised(
      child: GestureDetector(
        onTap: () => PhotoPicker.preview(photo.path),
        child: ClipRRect(borderRadius: BorderRadius.circular(22), child: LocalImage(photo.path)),
      ),
    );
  }
}

/// Processing units keep the evidence page: field photos and documents tabs.
class _EvidenceView extends GetView<PhotosController> {
  const _EvidenceView();

  @override
  Widget build(BuildContext context) {
    final kind = controller.kind;
    return Scaffold(
      floatingActionButton: Obx(
        () => FloatingActionButton.extended(
          onPressed: () => controller.add(kind.value),
          icon: Icon(kind.value == PhotoKind.document ? Icons.document_scanner_rounded : Icons.add_a_photo_rounded),
          label: Text(
            kind.value == PhotoKind.document ? 'Add document' : 'Add photo',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
      body: AmbientBackground(
        child: Obx(() {
          final items = controller.of(kind.value);
          return CustomScrollView(
            slivers: [
              PageHeader(title: 'Evidence', subtitle: '${controller.subject.name} · ${controller.subject.subtitle}'),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: PillTabs<PhotoKind>(
                    values: const [PhotoKind.field, PhotoKind.document],
                    selected: kind.value,
                    icon: (k) => k == PhotoKind.field ? Icons.landscape_rounded : Icons.description_rounded,
                    label: (k) => '${k.label} ${controller.of(k).length}',
                    onChanged: (k) => kind.value = k,
                  ),
                ),
              ),
              if (controller.isLoading.value)
                const SliverFillRemaining(child: LoadingView())
              else if (items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: kind.value == PhotoKind.document ? Icons.description_outlined : Icons.photo_camera_outlined,
                    title: kind.value == PhotoKind.document ? 'No documents yet' : 'No photos yet',
                    message: kind.value == PhotoKind.document
                        ? 'Photograph farm records, receipts and certificates.'
                        : 'Capture the plot, boundaries, inputs and storage.',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
                  sliver: SliverGrid.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, i) => GestureDetector(
                      onTap: () => PhotoPicker.preview(items[i].path),
                      child: ClipRRect(borderRadius: BorderRadius.circular(22), child: LocalImage(items[i].path)),
                    ).entrance(i),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}
