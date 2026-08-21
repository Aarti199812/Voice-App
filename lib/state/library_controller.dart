import 'package:flutter/foundation.dart';

import '../models/voice_note.dart';
import '../services/library_store.dart';
import '../utils/library_groups.dart';

class LibraryController extends ChangeNotifier {
  LibraryController({LibraryStore? store}) : _store = store ?? LibraryStore();

  final LibraryStore _store;
  final List<VoiceNote> _notes = [];
  String _query = '';
  bool _favoritesOnly = false;
  bool loading = true;

  List<VoiceNote> get notes => List.unmodifiable(_notes);
  String get query => _query;
  bool get favoritesOnly => _favoritesOnly;

  List<VoiceNote> get visibleNotes {
    final needle = _query.trim().toLowerCase();
    return _notes.where((note) {
      if (_favoritesOnly && !note.isFavorite) return false;
      if (needle.isEmpty) return true;
      return note.title.toLowerCase().contains(needle);
    }).toList();
  }

  Map<String, List<VoiceNote>> groupedVisible({DateTime? now}) {
    return groupNotes(visibleNotes, now: now);
  }

  Future<String> pathFor(VoiceNote note) => _store.audioPathFor(note.fileName);

  Future<void> load() async {
    loading = true;
    notifyListeners();
    final loaded = await _store.loadNotes();
    _notes
      ..clear()
      ..addAll(loaded);
    loading = false;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setFavoritesOnly(bool value) {
    _favoritesOnly = value;
    notifyListeners();
  }

  Future<VoiceNote> addRecording(RecordingResult result, {String? title}) async {
    final note = VoiceNote(
      id: result.id,
      title: title ?? _nextRecordingTitle(),
      fileName: result.fileName,
      createdAt: result.createdAt,
      duration: result.duration,
      waveform: result.waveform,
    );
    _notes.insert(0, note);
    await _store.saveNotes(_notes);
    notifyListeners();
    return note;
  }

  String _nextRecordingTitle() {
    const base = 'New Recording';
    final titles = _notes.map((n) => n.title).toSet();
    if (!titles.contains(base)) return base;
    var i = 2;
    while (titles.contains('$base $i')) {
      i++;
    }
    return '$base $i';
  }

  Future<void> rename(VoiceNote note, String title) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    note.title = trimmed;
    await _store.saveNotes(_notes);
    notifyListeners();
  }

  Future<void> toggleFavorite(VoiceNote note) async {
    note.isFavorite = !note.isFavorite;
    await _store.saveNotes(_notes);
    notifyListeners();
  }

  Future<void> delete(VoiceNote note) async {
    _notes.removeWhere((item) => item.id == note.id);
    await _store.deleteAudio(note.fileName);
    await _store.saveNotes(_notes);
    notifyListeners();
  }
}
