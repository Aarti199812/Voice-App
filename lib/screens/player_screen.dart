import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/voice_note.dart';
import '../state/library_controller.dart';
import '../state/player_controller.dart';
import '../theme/clarion_theme.dart';
import '../utils/formatters.dart';
import '../widgets/listening_waves.dart';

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
      return const Scaffold(backgroundColor: ClarionColors.night);
    }

    final duration = player.duration == Duration.zero ? note.duration : player.duration;
    final progress = duration.inMilliseconds <= 0
        ? 0.0
        : (player.position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: ClarionColors.night,
      ),
      child: Scaffold(
        backgroundColor: ClarionColors.night,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.15),
              radius: 1.15,
              colors: [Color(0xFF141A32), Color(0xFF070B18)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(CupertinoIcons.back, color: Colors.white70),
                      ),
                      const Expanded(
                        child: Text(
                          'Voice Recorder',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _openMenu(context, note),
                        icon: const Icon(CupertinoIcons.ellipsis_circle, color: Colors.white70),
                      ),
                    ],
                  ),
                  Expanded(
                    child: ListeningWaves(
                      active: player.playing,
                      intensity: player.playing ? 0.7 : 0.32,
                    ),
                  ),
                  Text(
                    note.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatNoteDate(note.createdAt),
                    style: const TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                  const SizedBox(height: 22),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                      activeTrackColor: Colors.white,
                      inactiveTrackColor: Colors.white24,
                      thumbColor: Colors.white,
                    ),
                    child: Slider(
                      value: progress,
                      onChanged: (value) {
                        if (duration.inMilliseconds <= 0) return;
                        player.seek(
                          Duration(milliseconds: (duration.inMilliseconds * value).round()),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        Text(
                          formatCompact(player.position),
                          style: const TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                        const Spacer(),
                        Text(
                          formatRemaining(player.position, duration),
                          style: const TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  if (player.error != null) ...[
                    const SizedBox(height: 8),
                    Text(player.error!, style: const TextStyle(color: ClarionColors.danger)),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        onPressed: () => player.skip(const Duration(seconds: -15)),
                        icon: const Icon(CupertinoIcons.gobackward_15, color: Colors.white, size: 32),
                      ),
                      GestureDetector(
                        onTap: player.toggle,
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: const BoxDecoration(
                            color: ClarionColors.pauseBlue,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            player.playing ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill,
                            color: Colors.white,
                            size: 34,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => player.skip(const Duration(seconds: 15)),
                        icon: const Icon(CupertinoIcons.goforward_15, color: Colors.white, size: 32),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Future<void> _openMenu(BuildContext context, VoiceNote note) async {
    final player = context.read<PlayerController>();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: ClarionColors.nightBar,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(
                    note.isFavorite ? CupertinoIcons.star_fill : CupertinoIcons.star,
                    color: note.isFavorite ? ClarionColors.gold : Colors.white,
                  ),
                  title: Text(
                    note.isFavorite ? 'Remove favorite' : 'Add to favorites',
                    style: const TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    context.read<LibraryController>().toggleFavorite(note);
                    Navigator.pop(sheetContext);
                  },
                ),
                ListTile(
                  leading: const Icon(CupertinoIcons.gauge, color: Colors.white),
                  title: Text('Speed  ${player.speed}x', style: const TextStyle(color: Colors.white)),
                  onTap: () {
                    player.cycleSpeed();
                    Navigator.pop(sheetContext);
                  },
                ),
                ListTile(
                  leading: const Icon(CupertinoIcons.pencil, color: Colors.white),
                  title: const Text('Rename', style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _rename(context, note.title);
                  },
                ),
                ListTile(
                  leading: const Icon(CupertinoIcons.share, color: Colors.white),
                  title: const Text('Share', style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _share(context);
                  },
                ),
                ListTile(
                  leading: const Icon(CupertinoIcons.trash, color: ClarionColors.danger),
                  title: const Text('Delete', style: TextStyle(color: ClarionColors.danger)),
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
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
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
      await Share.shareXFiles([XFile(path)], subject: note.title, text: note.title);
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
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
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
