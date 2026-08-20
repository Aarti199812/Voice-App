import 'package:clarion/models/voice_note.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('VoiceNote round-trips through JSON', () {
    final note = VoiceNote(
      id: 'abc',
      title: 'Standup',
      fileName: 'abc.m4a',
      createdAt: DateTime.utc(2026, 8, 20, 10, 30),
      duration: const Duration(seconds: 42),
      waveform: const [0.1, 0.4, 0.9],
      isFavorite: true,
    );

    final restored = VoiceNote.fromJson(note.toJson());
    expect(restored.id, 'abc');
    expect(restored.title, 'Standup');
    expect(restored.fileName, 'abc.m4a');
    expect(restored.duration, const Duration(seconds: 42));
    expect(restored.waveform, [0.1, 0.4, 0.9]);
    expect(restored.isFavorite, isTrue);
    expect(restored.createdAt.toUtc(), DateTime.utc(2026, 8, 20, 10, 30));
  });

  test('quality maps to encoder settings', () {
    expect(RecordQuality.high.bitRate, 128000);
    expect(RecordQuality.studio.sampleRate, 48000);
    expect(RecordQualityX.fromName('studio'), RecordQuality.studio);
    expect(RecordQualityX.fromName('nope'), RecordQuality.high);
  });
}
