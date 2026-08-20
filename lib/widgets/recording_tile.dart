import 'package:flutter/material.dart';

import '../models/voice_note.dart';
import '../theme/clarion_theme.dart';
import '../utils/formatters.dart';
import 'soft_ui.dart';
import 'waveform.dart';

class RecordingTile extends StatelessWidget {
  const RecordingTile({
    super.key,
    required this.note,
    required this.onTap,
    required this.onFavorite,
    this.playing = false,
  });

  final VoiceNote note;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final bool playing;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: playing ? const Color(0xFFD7EAF7) : ClarionColors.card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: SoftShadows.raised(dip: 0.45),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        note.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: ClarionColors.inkStrong,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onFavorite,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        note.isFavorite
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: note.isFavorite
                            ? ClarionColors.gold
                            : ClarionColors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                WaveformView(
                  samples: note.waveform,
                  height: 42,
                  progress: playing ? 1 : 0,
                  color: ClarionColors.shadow,
                  playedColor: playing ? ClarionColors.accent : ClarionColors.muted,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      formatDuration(note.duration),
                      style: const TextStyle(
                        color: ClarionColors.accent,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '·  ${formatNoteDate(note.createdAt)}',
                      style: const TextStyle(
                        color: ClarionColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
