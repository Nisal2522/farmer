import 'package:flutter/material.dart';

import '../../../core/widgets/common.dart';
import '../../../core/widgets/photo_picker.dart';

/// Note photo tile: displays the captured photo with a delete button, or an add-photo slot.
class NoteImageTileView extends StatelessWidget {
  final String? imagePath;
  final VoidCallback onAddTap;
  final ValueChanged<String> onDeleteTap;

  const NoteImageTileView({
    super.key,
    required this.imagePath,
    required this.onAddTap,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final path = imagePath;

    if (path != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Material(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
          child: InkWell(
            onTap: () => PhotoPicker.preview(path),
            child: Stack(
              fit: StackFit.expand,
              children: [
                LocalImage(path),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: Colors.black54,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => onDeleteTap(path),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(Icons.close_rounded, color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: scheme.onSurface.withValues(alpha: 0.08)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onAddTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add_a_photo_outlined, color: scheme.primary, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              'Add Image',
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
