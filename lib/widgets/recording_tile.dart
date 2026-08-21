import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/voice_note.dart';
import '../theme/clarion_theme.dart';
import '../utils/formatters.dart';

class RecordingTile extends StatelessWidget {
  const RecordingTile({
    super.key,
    required this.note,
    required this.expanded,
    required this.playing,
    required this.position,
    required this.duration,
    required this.onTap,
    required this.onPlay,
    required this.onSkipBack,
    required this.onSkipForward,
    required this.onDelete,
    required this.onMore,
    required this.onSeek,
    this.editing = false,
    this.onOpenPlayer,
  });

  final VoiceNote note;
  final bool expanded;
  final bool playing;
  final bool editing;
  final Duration position;
  final Duration duration;
  final VoidCallback onTap;
  final VoidCallback onPlay;
  final VoidCallback onSkipBack;
  final VoidCallback onSkipForward;
  final VoidCallback onDelete;
  final VoidCallback onMore;
  final VoidCallback? onOpenPlayer;
  final ValueChanged<double> onSeek;

  @override
  Widget build(BuildContext context) {
    final time = formatListTime(note.createdAt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: editing ? onDelete : onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 8, 10),
            child: Row(
              children: [
                if (editing) ...[
                  const Icon(CupertinoIcons.minus_circle_fill, color: ClarionColors.record, size: 22),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: ClarionColors.inkStrong,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        time,
                        style: const TextStyle(
                          fontSize: 14,
                          color: ClarionColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!editing)
                  IconButton(
                    onPressed: onMore,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      CupertinoIcons.ellipsis_circle,
                      color: ClarionColors.accent,
                      size: 26,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (expanded && !editing) _ExpandedPlayer(
          playing: playing,
          position: position,
          duration: duration,
          onPlay: onPlay,
          onSkipBack: onSkipBack,
          onSkipForward: onSkipForward,
          onDelete: onDelete,
          onSeek: onSeek,
          onOpenPlayer: onOpenPlayer,
        ),
        const Divider(height: 1, thickness: 0.5, color: ClarionColors.hairline, indent: 20),
      ],
    );
  }
}

class _ExpandedPlayer extends StatelessWidget {
  const _ExpandedPlayer({
    required this.playing,
    required this.position,
    required this.duration,
    required this.onPlay,
    required this.onSkipBack,
    required this.onSkipForward,
    required this.onDelete,
    required this.onSeek,
    this.onOpenPlayer,
  });

  final bool playing;
  final Duration position;
  final Duration duration;
  final VoidCallback onPlay;
  final VoidCallback onSkipBack;
  final VoidCallback onSkipForward;
  final VoidCallback onDelete;
  final VoidCallback? onOpenPlayer;
  final ValueChanged<double> onSeek;

  @override
  Widget build(BuildContext context) {
    final progress = duration.inMilliseconds <= 0
        ? 0.0
        : (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              activeTrackColor: const Color(0xFF3A3A3C),
              inactiveTrackColor: const Color(0xFFD1D1D6),
              thumbColor: const Color(0xFF3A3A3C),
            ),
            child: Slider(
              value: progress,
              onChanged: onSeek,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                Text(
                  formatCompact(position),
                  style: const TextStyle(fontSize: 12, color: ClarionColors.muted),
                ),
                const Spacer(),
                Text(
                  formatRemaining(position, duration),
                  style: const TextStyle(fontSize: 12, color: ClarionColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: onOpenPlayer,
                icon: const Icon(CupertinoIcons.waveform, color: ClarionColors.accent),
              ),
              IconButton(
                onPressed: onSkipBack,
                icon: const Icon(CupertinoIcons.gobackward_15, color: ClarionColors.accent, size: 28),
              ),
              IconButton(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  onPlay();
                },
                icon: Icon(
                  playing ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill,
                  color: ClarionColors.inkStrong,
                  size: 36,
                ),
              ),
              IconButton(
                onPressed: onSkipForward,
                icon: const Icon(CupertinoIcons.goforward_15, color: ClarionColors.accent, size: 28),
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(CupertinoIcons.trash, color: ClarionColors.accent),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String formatListTime(DateTime value) {
  final label = formatNoteDate(value);
  if (label.startsWith('Today')) {
    return label.split('·').last.trim();
  }
  return label;
}
