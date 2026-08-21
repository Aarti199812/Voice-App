import 'package:clarion/models/voice_note.dart';
import 'package:clarion/utils/amplitude.dart';
import 'package:clarion/utils/formatters.dart';
import 'package:clarion/utils/library_groups.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatDuration', () {
    test('formats minutes and seconds', () {
      expect(formatDuration(const Duration(seconds: 5)), '00:05');
      expect(formatDuration(const Duration(minutes: 3, seconds: 9)), '03:09');
    });

    test('includes hours when needed', () {
      expect(
        formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03',
      );
    });
  });

  group('formatClock', () {
    test('starts at zero like a voice recorder', () {
      expect(formatClock(Duration.zero), '00:00:00');
    });

    test('ticks seconds then minutes then hours', () {
      expect(formatClock(const Duration(seconds: 1)), '00:00:01');
      expect(formatClock(const Duration(minutes: 2, seconds: 32)), '00:02:32');
      expect(formatClock(const Duration(hours: 1, minutes: 2, seconds: 3)), '01:02:03');
    });
  });

  group('formatCompact', () {
    test('drops the leading zero on minutes', () {
      expect(formatCompact(const Duration(seconds: 4)), '0:04');
      expect(formatCompact(const Duration(minutes: 12, seconds: 5)), '12:05');
    });

    test('remaining time is signed', () {
      expect(
        formatRemaining(const Duration(seconds: 4), const Duration(seconds: 12)),
        '-0:08',
      );
    });
  });

  group('groupLabelFor', () {
    final now = DateTime(2026, 8, 20, 15, 0);

    test('labels today, yesterday, and this week', () {
      expect(groupLabelFor(DateTime(2026, 8, 20, 9), now: now), 'Today');
      expect(groupLabelFor(DateTime(2026, 8, 19, 9), now: now), 'Yesterday');
      expect(groupLabelFor(DateTime(2026, 8, 18, 9), now: now), 'This week');
    });
  });

  group('amplitude', () {
    test('normalizes silence and peaks', () {
      expect(normalizeDb(-90), 0);
      expect(normalizeDb(0), 1);
      expect(normalizeDb(-25), closeTo(0.5, 0.01));
    });

    test('downsamples by peak', () {
      final samples = [0.1, 0.8, 0.2, 0.4];
      expect(downsampleWaveform(samples, 2), [0.8, 0.4]);
    });

    test('keeps a rolling live window', () {
      var live = <double>[];
      for (var i = 0; i < 5; i++) {
        live = appendLiveSample(live, i / 10, maxBars: 3);
      }
      expect(live, [0.2, 0.3, 0.4]);
    });
  });

  test('groups notes by day', () {
    final now = DateTime(2026, 8, 20, 18);
    final notes = [
      VoiceNote(
        id: '1',
        title: 'A',
        fileName: '1.m4a',
        createdAt: DateTime(2026, 8, 20, 10),
        duration: const Duration(seconds: 3),
        waveform: const [],
      ),
      VoiceNote(
        id: '2',
        title: 'B',
        fileName: '2.m4a',
        createdAt: DateTime(2026, 8, 19, 10),
        duration: const Duration(seconds: 3),
        waveform: const [],
      ),
    ];
    final groups = groupNotes(notes, now: now);
    expect(groups.keys.toList(), ['Today', 'Yesterday']);
    expect(groups['Today']!.single.id, '1');
  });
}
