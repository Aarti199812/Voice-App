import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/voice_note.dart';

class LibraryStore {
  Directory? _root;

  Future<Directory> root() async {
    if (_root != null) return _root!;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'clarion'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final recordings = Directory(p.join(dir.path, 'recordings'));
    if (!await recordings.exists()) {
      await recordings.create(recursive: true);
    }
    _root = dir;
    return dir;
  }

  Future<String> recordingsDir() async {
    return p.join((await root()).path, 'recordings');
  }

  Future<String> audioPathFor(String fileName) async {
    return p.join(await recordingsDir(), fileName);
  }

  Future<File> _indexFile() async {
    return File(p.join((await root()).path, 'library.json'));
  }

  Future<List<VoiceNote>> loadNotes() async {
    final file = await _indexFile();
    if (!await file.exists()) return [];
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(VoiceNote.fromJson)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return [];
    }
  }

  Future<void> saveNotes(List<VoiceNote> notes) async {
    final file = await _indexFile();
    final payload = jsonEncode(notes.map((note) => note.toJson()).toList());
    await file.writeAsString(payload);
  }

  Future<void> deleteAudio(String fileName) async {
    final file = File(await audioPathFor(fileName));
    if (await file.exists()) {
      await file.delete();
    }
  }
}
