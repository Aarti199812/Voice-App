import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/voice_note.dart';
import '../state/library_controller.dart';
import '../state/player_controller.dart';
import '../theme/clarion_theme.dart';
import '../utils/formatters.dart';
import '../widgets/soft_ui.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerController>();
    final note = player.current;

    if (note == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Navigator.of(context).canPop()) Navigator.of(context).pop();
      });
      return const Scaffold(backgroundColor: ClarionColors.canvas);
    }

    final duration = player.duration == Duration.zero ? note.duration : player.duration;

    return Scaffold(
      backgroundColor: ClarionColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SoftBackChip(onPressed: () => Navigator.of(context).pop()),
              const SizedBox(height: 10),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400, maxHeight: 740),
                    child: SoftPlayerCard(
                      title: note.title,
                      subtitle: formatNoteDate(note.createdAt),
                      onBack: () => Navigator.of(context).pop(),
                      onMenu: () => _openMenu(context, note),
                      spinning: player.playing,
                      bottom: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                      SoftSeekBar(
                        progress: player.progress,
                        position: player.position,
                        duration: duration,
                        onSeek: (value) {
                          if (duration.inMilliseconds <= 0) return;
                          player.seek(
                            Duration(
                              milliseconds: (duration.inMilliseconds * value).round(),
                            ),
                          );
                        },
                      ),
                      if (player.error != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          player.error!,
                          style: const TextStyle(color: ClarionColors.danger),
                        ),
                      ],
                      const SizedBox(height: 18),
                      SoftControlRow(
                        left: SoftCircleButton(
                          icon: Icons.stop_rounded,
                          onPressed: player.stop,
                          size: 62,
                          iconSize: 26,
                          iconColor: ClarionColors.ink,
                          onWater: true,
                        ),
                        center: SoftPlayButton(
                          icon: Icons.play_arrow_rounded,
                          onPressed: () {
                            if (!player.playing) player.toggle();
                          },
                        ),
                        right: SoftCircleButton(
                          icon: Icons.pause_rounded,
                          onPressed: () {
                            if (player.playing) player.toggle();
                          },
                          size: 62,
                          iconSize: 26,
                          iconColor: ClarionColors.ink,
                          onWater: true,
                        ),
                      ),
                        ],
                      ),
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

  static Future<void> _openMenu(BuildContext context, VoiceNote note) async {
    final player = context.read<PlayerController>();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: ClarionColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ClarionColors.shadow,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: Icon(
                    note.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: note.isFavorite ? ClarionColors.gold : ClarionColors.ink,
                  ),
                  title: Text(note.isFavorite ? 'Remove favorite' : 'Add to favorites'),
                  onTap: () {
                    context.read<LibraryController>().toggleFavorite(note);
                    Navigator.pop(sheetContext);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.speed_rounded, color: ClarionColors.ink),
                  title: Text('Speed  ${player.speed}x'),
                  onTap: () {
                    player.cycleSpeed();
                    Navigator.pop(sheetContext);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.edit_outlined, color: ClarionColors.ink),
                  title: const Text('Rename'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _rename(context, note.title);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.ios_share_rounded, color: ClarionColors.ink),
                  title: const Text('Share'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _share(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded, color: ClarionColors.danger),
                  title: const Text('Delete'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _delete(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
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
