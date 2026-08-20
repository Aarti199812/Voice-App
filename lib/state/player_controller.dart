import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/voice_note.dart';
import '../services/library_store.dart';

class PlayerController extends ChangeNotifier {
  PlayerController({LibraryStore? store}) : _store = store ?? LibraryStore() {
    _bind();
  }

  final LibraryStore _store;
  final AudioPlayer _player = AudioPlayer();

  VoiceNote? current;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  bool playing = false;
  double speed = 1.0;
  String? error;

  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<PlayerState>? _stateSub;

  bool get hasTrack => current != null;

  double get progress {
    if (duration.inMilliseconds <= 0) return 0;
    return (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
  }

  void _bind() {
    _positionSub = _player.positionStream.listen((value) {
      position = value;
      notifyListeners();
    });
    _durationSub = _player.durationStream.listen((value) {
      if (value != null) {
        duration = value;
        notifyListeners();
      }
    });
    _stateSub = _player.playerStateStream.listen((state) {
      playing =
          state.playing && state.processingState != ProcessingState.completed;
      if (state.processingState == ProcessingState.completed) {
        playing = false;
        position = duration;
      }
      notifyListeners();
    });
  }

  Future<void> open(VoiceNote note) async {
    error = null;
    current = note;
    duration = note.duration;
    position = Duration.zero;
    notifyListeners();
    try {
      final path = await _store.audioPathFor(note.fileName);
      await _player.setFilePath(path);
      await _player.setSpeed(speed);
      duration = _player.duration ?? note.duration;
      notifyListeners();
    } catch (_) {
      error = 'Could not open this recording.';
      notifyListeners();
    }
  }

  Future<void> toggle() async {
    if (current == null) return;
    if (playing) {
      await _player.pause();
      return;
    }
    if (duration > Duration.zero && position >= duration) {
      await _player.seek(Duration.zero);
    }
    await _player.play();
  }

  Future<void> seek(Duration value) async {
    var next = value;
    if (next < Duration.zero) next = Duration.zero;
    if (duration > Duration.zero && next > duration) next = duration;
    await _player.seek(next);
  }

  Future<void> skip(Duration offset) {
    return seek(position + offset);
  }

  Future<void> cycleSpeed() async {
    const steps = [0.75, 1.0, 1.25, 1.5, 2.0];
    final index = steps.indexOf(speed);
    speed = steps[(index + 1) % steps.length];
    await _player.setSpeed(speed);
    notifyListeners();
  }

  Future<void> stop() async {
    await _player.stop();
    playing = false;
    position = Duration.zero;
    notifyListeners();
  }

  void refresh() => notifyListeners();

  Future<void> close() async {
    await _player.stop();
    current = null;
    playing = false;
    position = Duration.zero;
    duration = Duration.zero;
    notifyListeners();
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    _stateSub?.cancel();
    _player.dispose();
    super.dispose();
  }
}
