import 'package:flutter/material.dart';

import '../models/voice_note.dart';
import '../theme/clarion_theme.dart';
import '../utils/formatters.dart';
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
    return Material(
      color: playing ? ClarionColors.panelStrong : ClarionColors.panel,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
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
                        color: ClarionColors.cream,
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
                color: ClarionColors.line,
                playedColor: playing ? ClarionColors.gold : ClarionColors.muted,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    formatDuration(note.duration),
                    style: const TextStyle(
                      color: ClarionColors.goldSoft,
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
    );
  }
}
