import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/voice_note.dart';
import '../state/library_controller.dart';
import '../state/player_controller.dart';
import '../state/recorder_controller.dart';
import '../theme/clarion_theme.dart';
import '../widgets/empty_library.dart';
import '../widgets/recording_tile.dart';
import 'player_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _search = TextEditingController();
  String? _expandedId;
  var _editing = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openRecorder() async {
    await context.read<PlayerController>().stop();
    final recorder = context.read<RecorderController>();
    if (recorder.state == CaptureState.idle) {
      await recorder.start();
    }
    if (!mounted) return;
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }
  }

  Future<void> _select(VoiceNote note, {bool play = false}) async {
    setState(() {
      _expandedId = note.id;
      _editing = false;
    });
    final player = context.read<PlayerController>();
    if (player.current?.id != note.id) {
      await player.open(note);
    }
    if (play && mounted) await player.toggle();
  }

  Future<void> _openPlayer(VoiceNote note) async {
    final player = context.read<PlayerController>();
    if (player.current?.id != note.id) {
      await player.open(note);
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => const PlayerScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  Future<void> _confirmDelete(VoiceNote note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete recording?'),
          content: Text('“${note.title}” will be removed.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;
    final player = context.read<PlayerController>();
    if (player.current?.id == note.id) {
      await player.close();
    }
    await context.read<LibraryController>().delete(note);
    if (_expandedId == note.id && mounted) {
      setState(() => _expandedId = null);
    }
  }

  Future<void> _more(VoiceNote note) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: ClarionColors.shadow,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              ListTile(
                leading: Icon(
                  note.isFavorite ? CupertinoIcons.star_fill : CupertinoIcons.star,
                  color: note.isFavorite ? ClarionColors.gold : ClarionColors.ink,
                ),
                title: Text(note.isFavorite ? 'Remove favorite' : 'Add to favorites'),
                onTap: () {
                  context.read<LibraryController>().toggleFavorite(note);
                  Navigator.pop(sheetContext);
                },
              ),
              ListTile(
                leading: const Icon(CupertinoIcons.pencil, color: ClarionColors.ink),
                title: const Text('Rename'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _rename(note);
                },
              ),
              ListTile(
                leading: const Icon(CupertinoIcons.share, color: ClarionColors.ink),
                title: const Text('Share'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _share(note);
                },
              ),
              ListTile(
                leading: const Icon(CupertinoIcons.waveform, color: ClarionColors.ink),
                title: const Text('Open listening player'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openPlayer(note);
                },
              ),
              ListTile(
                leading: const Icon(CupertinoIcons.trash, color: ClarionColors.danger),
                title: const Text('Delete'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _confirmDelete(note);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _rename(VoiceNote note) async {
    final controller = TextEditingController(text: note.title);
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
    if (!mounted || next == null) return;
    await context.read<LibraryController>().rename(note, next);
    context.read<PlayerController>().refresh();
  }

  Future<void> _share(VoiceNote note) async {
    final path = await context.read<LibraryController>().pathFor(note);
    try {
      await Share.shareXFiles([XFile(path)], subject: note.title, text: note.title);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not share this recording')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryController>();
    final player = context.watch<PlayerController>();
    final notes = library.visibleNotes;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      }
                    },
                    icon: const Icon(CupertinoIcons.back, color: ClarionColors.accent),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => setState(() => _editing = !_editing),
                    child: Text(
                      _editing ? 'Done' : 'Edit',
                      style: const TextStyle(
                        color: ClarionColors.accent,
                        fontSize: 17,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                'All Recordings',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  color: ClarionColors.inkStrong,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                controller: _search,
                onChanged: library.setQuery,
                decoration: InputDecoration(
                  hintText: 'Search',
                  prefixIcon: const Icon(CupertinoIcons.search, color: ClarionColors.muted, size: 18),
                  filled: true,
                  fillColor: ClarionColors.search,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            if (library.notes.any((n) => n.isFavorite))
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Row(
                  children: [
                    _Filter(
                      label: 'All',
                      selected: !library.favoritesOnly,
                      onTap: () => library.setFavoritesOnly(false),
                    ),
                    const SizedBox(width: 8),
                    _Filter(
                      label: 'Favorites',
                      selected: library.favoritesOnly,
                      onTap: () => library.setFavoritesOnly(true),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: library.loading
                  ? const Center(child: CircularProgressIndicator(color: ClarionColors.accent))
                  : notes.isEmpty
                      ? EmptyLibrary(searching: library.query.isNotEmpty || library.favoritesOnly)
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 120),
                          itemCount: notes.length,
                          itemBuilder: (context, index) {
                            final note = notes[index];
                            final selected = player.current?.id == note.id;
                            return RecordingTile(
                              note: note,
                              expanded: !_editing && _expandedId == note.id,
                              editing: _editing,
                              playing: selected && player.playing,
                              position: selected ? player.position : Duration.zero,
                              duration: selected
                                  ? (player.duration == Duration.zero ? note.duration : player.duration)
                                  : note.duration,
                              onTap: () => _select(note),
                              onPlay: () async {
                                if (!selected) {
                                  await _select(note, play: true);
                                  return;
                                }
                                await player.toggle();
                              },
                              onSkipBack: () => player.skip(const Duration(seconds: -15)),
                              onSkipForward: () => player.skip(const Duration(seconds: 15)),
                              onDelete: () => _confirmDelete(note),
                              onMore: () => _more(note),
                              onOpenPlayer: () => _openPlayer(note),
                              onSeek: (value) {
                                final total = selected
                                    ? (player.duration == Duration.zero ? note.duration : player.duration)
                                    : note.duration;
                                if (total.inMilliseconds <= 0) return;
                                player.seek(
                                  Duration(milliseconds: (total.inMilliseconds * value).round()),
                                );
                              },
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _editing
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _RecordButton(onPressed: _openRecorder),
            ),
    );
  }
}

class _Filter extends StatelessWidget {
  const _Filter({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? ClarionColors.accent : ClarionColors.search,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : ClarionColors.ink,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _RecordButton extends StatelessWidget {
  const _RecordButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 72,
        height: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.92),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFE5E5EA), width: 3.5),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: ClarionColors.record,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
