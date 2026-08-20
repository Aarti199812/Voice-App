import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/voice_note.dart';
import '../state/library_controller.dart';
import '../state/player_controller.dart';
import '../theme/clarion_theme.dart';
import '../widgets/clarion_mark.dart';
import '../widgets/empty_library.dart';
import '../widgets/player_sheet.dart';
import '../widgets/recording_tile.dart';
import '../widgets/soft_ui.dart';
import 'player_screen.dart';
import 'recorder_screen.dart';
import 'settings_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openRecorder() async {
    await Navigator.of(context).push(
      PageRouteBuilder<VoiceNote>(
        pageBuilder: (_, __, ___) => const RecorderScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  Future<void> _openPlayer(VoiceNote note) async {
    await context.read<PlayerController>().open(note);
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

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryController>();
    final player = context.watch<PlayerController>();
    final groups = library.groupedVisible();

    return Scaffold(
      backgroundColor: ClarionColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: ClarionColors.card,
                      shape: BoxShape.circle,
                      boxShadow: SoftShadows.raised(dip: 0.6),
                    ),
                    child: const Center(child: ClarionMark(size: 26)),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Clarion',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.6,
                            color: ClarionColors.inkStrong,
                          ),
                        ),
                        Text(
                          'Voice notes',
                          style: TextStyle(
                            color: ClarionColors.muted,
                            fontSize: 13,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SoftCircleButton(
                    icon: Icons.tune_rounded,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SettingsScreen(),
                        ),
                      );
                    },
                    size: 46,
                    iconSize: 22,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: TextField(
                controller: _search,
                onChanged: library.setQuery,
                decoration: const InputDecoration(
                  hintText: 'Search recordings',
                  prefixIcon: Icon(Icons.search_rounded, color: ClarionColors.muted),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All',
                    selected: !library.favoritesOnly,
                    onTap: () => library.setFavoritesOnly(false),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Favorites',
                    selected: library.favoritesOnly,
                    onTap: () => library.setFavoritesOnly(true),
                  ),
                  const Spacer(),
                  Text(
                    '${library.visibleNotes.length}',
                    style: const TextStyle(
                      color: ClarionColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: library.loading
                  ? const Center(
                      child: CircularProgressIndicator(color: ClarionColors.accent),
                    )
                  : library.visibleNotes.isEmpty
                      ? EmptyLibrary(searching: library.query.isNotEmpty || library.favoritesOnly)
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                          itemCount: groups.length,
                          itemBuilder: (context, index) {
                            final label = groups.keys.elementAt(index);
                            final notes = groups[label]!;
                            return _Group(
                              label: label,
                              notes: notes,
                              playingId: player.current?.id,
                              onOpen: _openPlayer,
                            );
                          },
                        ),
            ),
            if (player.hasTrack) MiniPlayerBar(onOpen: () => _openPlayer(player.current!)),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: player.hasTrack ? 64 : 8),
        child: _RecordCta(onPressed: _openRecorder),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({
    required this.label,
    required this.notes,
    required this.onOpen,
    this.playingId,
  });

  final String label;
  final List<VoiceNote> notes;
  final String? playingId;
  final ValueChanged<VoiceNote> onOpen;

  @override
  Widget build(BuildContext context) {
    final library = context.read<LibraryController>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10, left: 4),
            child: Text(
              label.toUpperCase(),
              style: const TextStyle(
                color: ClarionColors.muted,
                fontSize: 11,
                letterSpacing: 1.6,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ...notes.map((note) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Dismissible(
                key: ValueKey(note.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: ClarionColors.danger.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Icon(Icons.delete_outline_rounded, color: ClarionColors.danger),
                ),
                confirmDismiss: (_) async {
                  return showDialog<bool>(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: const Text('Delete recording?'),
                        content: Text('“${note.title}” will be removed.'),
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
                },
                onDismissed: (_) async {
                  final player = context.read<PlayerController>();
                  if (player.current?.id == note.id) {
                    await player.close();
                  }
                  await library.delete(note);
                },
                child: RecordingTile(
                  note: note,
                  playing: playingId == note.id,
                  onTap: () => onOpen(note),
                  onFavorite: () => library.toggleFavorite(note),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: ClarionColors.accent,
      backgroundColor: ClarionColors.card,
      labelStyle: TextStyle(
        color: selected ? Colors.white : ClarionColors.ink,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(color: selected ? ClarionColors.accent : Colors.transparent),
      showCheckmark: false,
      elevation: selected ? 0 : 1,
      shadowColor: ClarionColors.shadow,
    );
  }
}

class _RecordCta extends StatelessWidget {
  const _RecordCta({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          decoration: BoxDecoration(
            color: ClarionColors.card,
            borderRadius: BorderRadius.circular(999),
            boxShadow: SoftShadows.raised(dip: 0.85),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: ClarionColors.record,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Record',
                  style: TextStyle(
                    color: ClarionColors.inkStrong,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
