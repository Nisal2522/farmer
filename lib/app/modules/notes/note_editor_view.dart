import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/system_ui.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_snack.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/surfaces.dart';
import '../../data/models/models.dart';
import '../../routes/app_routes.dart';
import 'note_editor_controller.dart';
import 'widgets/note_image_tile_view.dart';
import 'widgets/note_speak_button_view.dart';
import 'widgets/note_switch_card_view.dart';
import 'widgets/note_voice_record_card_view.dart';

enum _NoteEditorTab { osp, note }

/// Add a note: header with category, subject card, OSP / Note tabs,
/// notes with voice typing, voice note card, NC switch, and photos.
class NoteEditorView extends StatefulWidget {
  const NoteEditorView({super.key});

  @override
  State<NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<NoteEditorView> {
  final NoteEditorController _controller = Get.find<NoteEditorController>();
  _NoteEditorTab _tab = _NoteEditorTab.note;

  void _changeTab(_NoteEditorTab tab) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUi.surface(
        theme.scaffoldBackgroundColor,
        dark: theme.brightness == Brightness.dark,
      ),
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          extendBody: true,
          body: AmbientBackground(
            child: CustomScrollView(
              slivers: [
                PageHeader(
                  title: 'Add New Audit',
                  subtitle: _controller.category,
                  subtitleSize: 16,
                  actions: [
                    TextButton(
                      onPressed: _controller.changeCategory,
                      child: const Text('Category'),
                    ),
                  ],
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 120),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _SubjectCard(subject: _controller.subject),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _TabChip(
                            icon: Icons.menu_book_rounded,
                            label: 'OSP',
                            selected: _tab == _NoteEditorTab.osp,
                            onTap: () async {
                              await Get.toNamed(Routes.osp);
                            },
                          ),
                          _TabChip(
                            icon: Icons.edit_note_rounded,
                            label: 'Note',
                            selected: _tab == _NoteEditorTab.note,
                            onTap: () => _changeTab(_NoteEditorTab.note),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (_tab == _NoteEditorTab.osp)
                        _OspTabCard(controller: _controller)
                      else ...[
                        _NotesSectionCard(controller: _controller),
                        const SizedBox(height: 14),
                        NoteVoiceRecordCardView(
                          isRecording: false,
                          isPlaying: false,
                          recordedPath: '',
                          recordDuration: Duration.zero,
                          playbackPosition: Duration.zero,
                          playbackDuration: Duration.zero,
                          onStartRecord: () => AppSnack.info(
                            'Voice Note',
                            'Audio recording is not configured yet. Use Speak for voice typing.',
                          ),
                          onStopRecord: () {},
                          onCancelRecord: () {},
                          onTogglePlay: () {},
                          onSeek: (_) {},
                          onDeleteRecording: () {},
                        ),
                        const SizedBox(height: 14),
                        Obx(
                          () => NoteSwitchCardView(
                            iconData: Icons.error_outline_rounded,
                            title: 'NC Note',
                            message: _controller.isNc
                                ? 'Marked as a non-conformity'
                                : 'Turn on to flag a non-conformity',
                            color: AppColors.amber,
                            value: _controller.isNc,
                            onChanged: _controller.setNc,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _PhotosSectionCard(controller: _controller),
                      ],
                    ]),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: _tab == _NoteEditorTab.note
              ? BottomActionBar(
                  child: Obx(
                    () => GradientButton(
                      label: _controller.isNc ? 'Save NC note' : 'Save note',
                      icon: Icons.check_rounded,
                      loading: _controller.isSaving.value,
                      gradient: _controller.isNc ? AppColors.amberGradient : null,
                      onPressed: _controller.save,
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({required this.subject});

  final SubjectRef subject;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: softShadow(context),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: subject.type == UnitType.production
                ? Text(
                    Fmt.initials(subject.name),
                    style: TextStyle(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  )
                : Icon(Icons.factory_rounded, color: scheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  subject.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primary : scheme.surface,
      borderRadius: BorderRadius.circular(100),
      child: InkWell(
        borderRadius: BorderRadius.circular(100),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
              color: selected ? scheme.primary : scheme.onSurface.withValues(alpha: 0.10),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? scheme.onPrimary : scheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? scheme.onPrimary : scheme.onSurface,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OspTabCard extends StatelessWidget {
  const _OspTabCard({required this.controller});

  final NoteEditorController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _SectionCard(
      iconData: Icons.menu_book_rounded,
      title: 'Organic System Plan',
      child: Obx(() {
        final text = controller.ospText.value;
        if (controller.ospLoading.value) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2.4)),
          );
        }
        return Text(
          text ?? 'No OSP details available.',
          style: TextStyle(
            color: text == null ? scheme.onSurfaceVariant : scheme.onSurface,
            fontSize: 15,
            height: 1.5,
          ),
        );
      }),
    );
  }
}

class _NotesSectionCard extends StatelessWidget {
  const _NotesSectionCard({required this.controller});

  final NoteEditorController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return _SectionCard(
      iconData: Icons.edit_note_rounded,
      title: 'Your notes',
      trailing: Obx(
        () => Text(
          '${controller.textLength.value} chars',
          style: TextStyle(color: scheme.outline, fontSize: 12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(
            () => TextField(
              controller: controller.textCtrl,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              textCapitalization: TextCapitalization.sentences,
              minLines: 6,
              maxLines: null,
              cursorColor: scheme.primary,
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 15,
                height: 1.4,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                fillColor: Colors.transparent,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: controller.isNc
                    ? 'Describe the non-conformity, the evidence and the advice given…'
                    : 'Write what you observed, or tap Speak…',
                hintStyle: TextStyle(
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                  fontSize: 15,
                ),
              ),
            ),
          ),
          Obx(() {
            final live = controller.liveText.value.trim();
            if (!controller.listening.value && live.isEmpty) {
              return const SizedBox.shrink();
            }
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                live.isEmpty ? 'Listening… speak now' : live,
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.lock_outline_rounded, size: 14, color: scheme.outline),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Saved on device',
                  style: TextStyle(color: scheme.outline, fontSize: 12),
                ),
              ),
              Obx(
                () => NoteSpeakButtonView(
                  isListening: controller.listening.value,
                  onTapped: controller.toggleVoice,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhotosSectionCard extends StatelessWidget {
  const _PhotosSectionCard({required this.controller});

  final NoteEditorController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Obx(() {
      final images = controller.images.toList();
      final canAdd = images.length < NoteEditorController.maxImages;
      final slots = <String?>[...images, if (canAdd) null];
      if (slots.length < 2) slots.add(null);

      return _SectionCard(
        iconData: Icons.photo_library_rounded,
        title: 'Photos',
        trailing: Text(
          '${images.length}/${NoteEditorController.maxImages}',
          style: TextStyle(color: scheme.outline, fontSize: 12),
        ),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: slots.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.1,
          ),
          itemBuilder: (context, index) => NoteImageTileView(
            imagePath: slots[index],
            onAddTap: controller.addImage,
            onDeleteTap: controller.removeImage,
          ),
        ),
      );
    });
  }
}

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
