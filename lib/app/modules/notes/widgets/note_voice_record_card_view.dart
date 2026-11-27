import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/surfaces.dart';

/// Single-line WhatsApp-style .wav voice note recorder and player card.
class NoteVoiceRecordCardView extends StatelessWidget {
  final bool isRecording;
  final bool isPlaying;
  final String recordedPath;
  final Duration recordDuration;
  final Duration playbackPosition;
  final Duration playbackDuration;
  final VoidCallback onStartRecord;
  final VoidCallback onStopRecord;
  final VoidCallback onCancelRecord;
  final VoidCallback onTogglePlay;
  final ValueChanged<Duration> onSeek;
  final VoidCallback onDeleteRecording;

  const NoteVoiceRecordCardView({
    super.key,
    required this.isRecording,
    required this.isPlaying,
    required this.recordedPath,
    required this.recordDuration,
    required this.playbackPosition,
    required this.playbackDuration,
    required this.onStartRecord,
    required this.onStopRecord,
    required this.onCancelRecord,
    required this.onTogglePlay,
    required this.onSeek,
    required this.onDeleteRecording,
  });

  bool get _hasRecording => recordedPath.isNotEmpty;

  String _formatDuration(Duration duration) {
    final int minutes = duration.inMinutes;
    final int seconds = duration.inSeconds.remainder(60);
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bool isActive = isRecording || _hasRecording;
    final Color accentColor = isRecording ? AppColors.danger : scheme.primary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: isActive
            ? Color.alphaBlend(accentColor.withValues(alpha: 0.08), scheme.surface)
            : scheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isActive ? accentColor.withValues(alpha: 0.4) : Colors.transparent,
        ),
        boxShadow: softShadow(context),
      ),
      child: isRecording
          ? _buildRecordingRow(context)
          : _hasRecording
              ? _buildPlaybackRow(context)
              : _buildIdleRow(context),
    );
  }

  Widget _buildIdleRow(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.mic_none_rounded, color: scheme.primary, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Voice Note',
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Tap mic to record audio (.wav)',
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
              ),
            ],
          ),
        ),
        Material(
          color: scheme.primary,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onStartRecord,
            child: const Padding(
              padding: EdgeInsets.all(10),
              child: Icon(Icons.mic_rounded, color: Colors.white, size: 22),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecordingRow(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            color: AppColors.danger,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          _formatDuration(recordDuration),
          style: TextStyle(
            color: scheme.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Recording .wav...',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12.5),
          ),
        ),
        IconButton(
          tooltip: 'Cancel',
          onPressed: onCancelRecord,
          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 22),
          visualDensity: VisualDensity.compact,
        ),
        const SizedBox(width: 4),
        Material(
          color: scheme.primary,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onStopRecord,
            child: const Padding(
              padding: EdgeInsets.all(10),
              child: Icon(Icons.stop_rounded, color: Colors.white, size: 22),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaybackRow(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final int maxMs = playbackDuration.inMilliseconds > 0
        ? playbackDuration.inMilliseconds
        : 1;
    final int posMs = playbackPosition.inMilliseconds.clamp(0, maxMs);

    return Row(
      children: [
        Material(
          color: scheme.primary,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTogglePlay,
            child: Padding(
              padding: const EdgeInsets.all(9),
              child: Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
              activeTrackColor: scheme.primary,
              inactiveTrackColor: scheme.primary.withValues(alpha: 0.2),
              thumbColor: scheme.primary,
            ),
            child: Slider(
              value: posMs.toDouble(),
              min: 0,
              max: maxMs.toDouble(),
              onChanged: (value) => onSeek(Duration(milliseconds: value.round())),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          _formatDuration(isPlaying ? playbackPosition : playbackDuration),
          style: TextStyle(
            color: scheme.onSurface,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          tooltip: 'Delete',
          onPressed: onDeleteRecording,
          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 20),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}
