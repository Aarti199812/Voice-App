import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../state/library_controller.dart';
import '../state/player_controller.dart';
import '../theme/clarion_theme.dart';
import '../utils/formatters.dart';
import 'waveform.dart';

class PlayerSheet extends StatelessWidget {
  const PlayerSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerController>();
    final note = player.current;
    if (note == null) return const SizedBox.shrink();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: ClarionColors.line,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    note.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: ClarionColors.cream,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => context.read<LibraryController>().toggleFavorite(note),
                  icon: Icon(
                    note.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: note.isFavorite ? ClarionColors.gold : ClarionColors.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                formatNoteDate(note.createdAt),
                style: const TextStyle(color: ClarionColors.muted),
              ),
            ),
            const SizedBox(height: 22),
            WaveformView(
              samples: note.waveform,
              progress: player.progress,
              height: 72,
              onSeek: (value) {
                final duration = player.duration;
                if (duration.inMilliseconds <= 0) return;
                player.seek(
                  Duration(
                    milliseconds: (duration.inMilliseconds * value).round(),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  formatDuration(player.position),
                  style: const TextStyle(
                    color: ClarionColors.muted,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const Spacer(),
                Text(
                  formatDuration(player.duration == Duration.zero ? note.duration : player.duration),
                  style: const TextStyle(
                    color: ClarionColors.muted,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            if (player.error != null) ...[
              const SizedBox(height: 8),
              Text(player.error!, style: const TextStyle(color: ClarionColors.danger)),
            ],
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _RoundControl(
                  icon: Icons.replay_10_rounded,
                  onPressed: () => player.skip(const Duration(seconds: -10)),
                ),
                _PlayControl(
                  playing: player.playing,
                  onPressed: player.toggle,
                ),
                _RoundControl(
                  icon: Icons.forward_10_rounded,
                  onPressed: () => player.skip(const Duration(seconds: 10)),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                _ChipButton(
                  label: '${player.speed}x',
                  onPressed: player.cycleSpeed,
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Rename',
                  onPressed: () => _rename(context, note.title),
                  icon: const Icon(Icons.edit_outlined, color: ClarionColors.cream),
                ),
                IconButton(
                  tooltip: 'Share',
                  onPressed: () => _share(context),
                  icon: const Icon(Icons.ios_share_rounded, color: ClarionColors.cream),
                ),
                IconButton(
                  tooltip: 'Delete',
                  onPressed: () => _delete(context),
                  icon: const Icon(Icons.delete_outline_rounded, color: ClarionColors.danger),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _rename(BuildContext context, String current) async {
    final controller = TextEditingController(text: current);
    final next = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Rename recording'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Title'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    if (!context.mounted || next == null) return;
    final player = context.read<PlayerController>();
    final note = player.current;
    if (note == null) return;
    await context.read<LibraryController>().rename(note, next);
    player.refresh();
  }

  static Future<void> _share(BuildContext context) async {
    final player = context.read<PlayerController>();
    final note = player.current;
    if (note == null) return;
    final path = await context.read<LibraryController>().pathFor(note);
    try {
      await Share.shareXFiles(
        [XFile(path)],
        subject: note.title,
        text: note.title,
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not share this recording')),
        );
      }
    }
  }

  static Future<void> _delete(BuildContext context) async {
    final player = context.read<PlayerController>();
    final note = player.current;
    if (note == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete recording?'),
          content: Text('“${note.title}” will be removed from this device.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (!context.mounted || confirmed != true) return;
    await context.read<LibraryController>().delete(note);
    await player.close();
    if (context.mounted) Navigator.pop(context);
  }
}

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
        color: ClarionColors.panelStrong,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
            child: Row(
              children: [
                const Icon(Icons.graphic_eq_rounded, color: ClarionColors.gold),
                const SizedBox(width: 10),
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
                          color: ClarionColors.cream,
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
                    color: ClarionColors.cream,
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
    );
  }
}

class _PlayControl extends StatelessWidget {
  const _PlayControl({required this.playing, required this.onPressed});

  final bool playing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ClarionColors.gold,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 74,
          height: 74,
          child: Icon(
            playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
            size: 36,
            color: ClarionColors.ink,
          ),
        ),
      ),
    );
  }
}

class _RoundControl extends StatelessWidget {
  const _RoundControl({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: ClarionColors.panel,
        foregroundColor: ClarionColors.cream,
        minimumSize: const Size(56, 56),
      ),
      icon: Icon(icon, size: 28),
    );
  }
}

class _ChipButton extends StatelessWidget {
  const _ChipButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      onPressed: onPressed,
      backgroundColor: ClarionColors.panel,
      side: const BorderSide(color: ClarionColors.line),
      label: Text(
        label,
        style: const TextStyle(
          color: ClarionColors.goldSoft,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
