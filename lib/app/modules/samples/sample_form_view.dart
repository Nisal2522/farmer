import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/photo_picker.dart';
import '../../core/widgets/surfaces.dart';
import '../../data/models/models.dart';
import 'sample_form_controller.dart';

/// "Add New Sample": section cards with plain text fields and one big
/// "Add" button at the bottom.
class SampleFormView extends GetView<SampleFormController> {
  const SampleFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: AmbientBackground(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: CustomScrollView(
            slivers: [
              PageHeader(
                title: 'Add New Sample',
                subtitle: '${controller.subject.name} · ${controller.subject.subtitle}',
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                sliver: SliverList.list(
                  children: [
                    _Section(
                      icon: Icons.inventory_2_rounded,
                      title: 'Product',
                      chip: Obx(
                        () => controller.hasProduct.value
                            ? const _Chip('Added', AppColors.success)
                            : const _Chip('Required', AppColors.danger),
                      ),
                      children: [
                        const _FieldLabel('Name of product', required: true),
                        _Input(controller.productCtrl, hint: 'Product name'),
                        if (controller.subject.products.length > 1) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final p in controller.subject.products)
                                ActionChip(label: Text(p), onPressed: () => controller.productCtrl.text = p),
                            ],
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    _Section(
                      icon: Icons.description_rounded,
                      title: 'Sampling details',
                      chip: Obx(
                        () => _Chip(
                          '${controller.detailsFilled.value}/${controller.detailCtrls.length} filled',
                          Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      children: [
                        const _FieldLabel('Reason of sampling'),
                        _Input(controller.reasonCtrl, hint: 'Reason', lines: 3),
                        const _FieldLabel(
                          'Sampling location',
                          help: 'Near the buffer zone, middle of the farm, near risky crop, other',
                        ),
                        _Input(controller.locationCtrl, hint: 'Description', lines: 3),
                        const _FieldLabel('Status of the crop', help: 'Harvesting stage, just after planting, etc.'),
                        _Input(controller.cropStatusCtrl, hint: 'Status', lines: 3),
                        const _FieldLabel(
                          'Sampling technique',
                          help: 'How the sample was taken, e.g. using what tools and where',
                        ),
                        _Input(controller.techniqueCtrl, hint: 'Technique', lines: 3),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _Section(
                      icon: Icons.draw_rounded,
                      title: 'Sampling map',
                      children: [SizedBox(height: 4), _MapPreview()],
                    ),
                    const SizedBox(height: 14),
                    _Section(
                      icon: Icons.qr_code_2_rounded,
                      title: 'Seal numbers',
                      chip: Obx(
                        () => controller.hasRequiredSeals.value
                            ? const _Chip('Added', AppColors.success)
                            : const _Chip('Required', AppColors.danger),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6, bottom: 12),
                          child: Text(
                            'Seal numbers and photos of the equally split sample',
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12.5),
                          ),
                        ),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.72,
                          children: [for (final k in SampleKind.values) _SealCard(k)],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: Obx(() => GradientButton(label: 'Add', loading: controller.isSaving.value, onPressed: controller.save)),
      ),
    );
  }
}

/// White card with an icon + title row (and an optional status chip).
class _Section extends StatelessWidget {
  const _Section({required this.icon, required this.title, required this.children, this.chip});

  final IconData icon;
  final String title;
  final Widget? chip;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: softShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: scheme.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              ?chip,
            ],
          ),
          ...children,
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Bold field name, a red * when required, and an optional grey hint line.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text, {this.required = false, this.help});

  final String text;
  final bool required;
  final String? help;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: text,
              children: [
                if (required)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(color: AppColors.danger),
                  ),
              ],
            ),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
          if (help != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(help!, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

/// Grey filled text box; [lines] > 1 makes it a taller multi-line box.
class _Input extends StatelessWidget {
  const _Input(this.ctrl, {required this.hint, this.lines = 1});

  final TextEditingController ctrl;
  final String hint;
  final int lines;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextField(
      controller: ctrl,
      minLines: lines,
      maxLines: lines == 1 ? 1 : lines + 3,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        hintText: hint,
        fillColor: scheme.onSurface.withValues(alpha: 0.05),
        alignLabelWithHint: true,
      ),
    );
  }
}

class _MapPreview extends GetView<SampleFormController> {
  const _MapPreview();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Obx(() {
      final png = controller.mapPng.value;
      return InkWell(
        onTap: controller.drawMap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 170,
          width: double.infinity,
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: softShadow(context),
            border: png == null ? Border.all(color: scheme.primary.withValues(alpha: 0.25), width: 1.5) : null,
          ),
          child: png != null
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.memory(png, fit: BoxFit.contain),
                    ),
                    const Positioned(
                      right: 8,
                      bottom: 8,
                      child: Chip(avatar: Icon(Icons.edit_rounded, size: 16), label: Text('Redraw')),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(Icons.draw_rounded, size: 28, color: scheme.primary),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Tap to sketch the plot',
                      style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Mark the buffer zone and sampling points',
                      style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
                    ),
                  ],
                ),
        ),
      );
    });
  }
}

/// One part of the split sample: name (+ red * when required), a small scan
/// button, the seal number box and a big "Add photo" box for the seal photo.
class _SealCard extends GetView<SampleFormController> {
  const _SealCard(this.kind);

  final SampleKind kind;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final required = SampleFormController.requiredSeals.contains(kind);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: kind.label,
                    children: [
                      if (required)
                        const TextSpan(
                          text: ' *',
                          style: TextStyle(color: AppColors.danger),
                        ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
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
          TextField(
            controller: controller.sealCtrls[kind],
            style: const TextStyle(fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              isDense: true,
              hintText: 'Seal no',
              fillColor: scheme.surface,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Obx(() {
              final path = controller.sealImages[kind];
              if (path == null) {
                return Material(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => controller.pickSealImage(kind),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined, color: scheme.primary, size: 26),
                        const SizedBox(height: 6),
                        Text(
                          'Add photo',
                          style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return GestureDetector(
                onTap: () => PhotoPicker.preview(path),
                onLongPress: () => controller.pickSealImage(kind),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.expand(child: LocalImage(path)),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
