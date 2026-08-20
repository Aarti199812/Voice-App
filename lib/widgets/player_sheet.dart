import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/player_controller.dart';
import '../theme/clarion_theme.dart';
import '../utils/formatters.dart';
import 'soft_ui.dart';

class MiniPlayerBar extends StatelessWidget {
  const MiniPlayerBar({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerController>();
    final note = player.current;
    if (note == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(22),
          child: Ink(
            decoration: BoxDecoration(
              color: ClarionColors.card,
              borderRadius: BorderRadius.circular(22),
              boxShadow: SoftShadows.raised(dip: 0.55),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
              child: Row(
                children: [
                  const AlbumDisc(size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          note.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: ClarionColors.inkStrong,
                          ),
                        ),
                        Text(
                          '${formatDuration(player.position)} / ${formatDuration(player.duration == Duration.zero ? note.duration : player.duration)}',
                          style: const TextStyle(
                            color: ClarionColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: player.toggle,
                    icon: Icon(
                      player.playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: ClarionColors.ink,
                    ),
                  ),
                  IconButton(
                    onPressed: player.close,
                    icon: const Icon(Icons.close_rounded, color: ClarionColors.muted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
