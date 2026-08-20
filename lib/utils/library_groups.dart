import '../models/voice_note.dart';
import 'formatters.dart';

Map<String, List<VoiceNote>> groupNotes(
  List<VoiceNote> notes, {
  DateTime? now,
}) {
  final groups = <String, List<VoiceNote>>{};
  for (final note in notes) {
    final label = groupLabelFor(note.createdAt, now: now);
    groups.putIfAbsent(label, () => []).add(note);
  }
  return groups;
}
