import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../models/voice_note.dart';
import '../services/library_store.dart';
import '../utils/amplitude.dart';
import 'settings_controller.dart';

enum CaptureState { idle, recording, paused }

class RecorderController extends ChangeNotifier {
  RecorderController(this._settings, {LibraryStore? store})
      : _store = store ?? LibraryStore();

  SettingsController _settings;
  final LibraryStore _store;
  final AudioRecorder _recorder = AudioRecorder();
  final _uuid = const Uuid();

  CaptureState state = CaptureState.idle;
  Duration elapsed = Duration.zero;
  final List<double> liveWaveform = [];
  final List<double> _capturedWaveform = [];
  String? error;
  String? _fileName;
  DateTime? _startedAt;

  Timer? _clock;
  final Stopwatch _watch = Stopwatch();
  StreamSubscription<Amplitude>? _ampSub;

  bool get isActive =>
      state == CaptureState.recording || state == CaptureState.paused;

  void attachSettings(SettingsController settings) {
    _settings = settings;
  }

  Future<bool> hasMicPermission() => _recorder.hasPermission();

  Future<bool> start() async {
    error = null;
    final allowed = await _recorder.hasPermission();
    if (!allowed) {
      error = 'Microphone access is needed to record.';
      notifyListeners();
      return false;
    }

    try {
      if (await _recorder.isRecording()) {
        await _recorder.stop();
      }

      final id = _uuid.v4();
      _startedAt = DateTime.now();
      final quality = _settings.quality;
      _fileName = '$id.m4a';
      final path = await _store.audioPathFor(_fileName!);
      final config = RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: quality.bitRate,
        sampleRate: quality.sampleRate,
        numChannels: 1,
        echoCancel: _settings.echoCancel,
        noiseSuppress: _settings.noiseSuppress,
        autoGain: true,
      );

      try {
        await _recorder.start(config, path: path);
      } catch (_) {
        _fileName = '$id.wav';
        await _recorder.start(
          RecordConfig(
            encoder: AudioEncoder.wav,
            sampleRate: quality.sampleRate,
            numChannels: 1,
          ),
          path: await _store.audioPathFor(_fileName!),
        );
      }

      liveWaveform.clear();
      _capturedWaveform.clear();
      elapsed = Duration.zero;
      _watch
        ..reset()
        ..start();
      state = CaptureState.recording;
      _startClock();
      await _listenAmplitude();
      await WakelockPlus.enable();
      notifyListeners();
      return true;
    } catch (_) {
      error = 'Could not start recording on this device.';
      state = CaptureState.idle;
      notifyListeners();
      return false;
    }
  }

  Future<void> pause() async {
    if (state != CaptureState.recording) return;
    await _recorder.pause();
    _watch.stop();
    elapsed = _watch.elapsed;
    state = CaptureState.paused;
    notifyListeners();
  }

  Future<void> resume() async {
    if (state != CaptureState.paused) return;
    await _recorder.resume();
    _watch.start();
    state = CaptureState.recording;
    notifyListeners();
  }

  Future<void> togglePause() async {
    if (state == CaptureState.recording) {
      await pause();
    } else if (state == CaptureState.paused) {
      await resume();
    }
  }

  Future<RecordingResult?> stop() async {
    if (!isActive) return null;
    final path = await _recorder.stop();
    _watch.stop();
    _clock?.cancel();
    await _ampSub?.cancel();
    await WakelockPlus.disable();

    final fileName = _fileName;
    final startedAt = _startedAt ?? DateTime.now();
    final duration = _watch.elapsed;
    final waveform = downsampleWaveform(_capturedWaveform, 96);
    _resetSession();

    if (path == null || fileName == null || duration.inMilliseconds < 400) {
      if (fileName != null) {
        await _store.deleteAudio(fileName);
      }
      error = duration.inMilliseconds < 400
          ? 'Recording was too short to save.'
          : 'Nothing was captured.';
      notifyListeners();
      return null;
    }

    return RecordingResult(
      id: fileName.replaceAll(RegExp(r'\.(m4a|wav)$'), ''),
      fileName: fileName,
      duration: duration,
      waveform: waveform,
      createdAt: startedAt,
    );
  }

  Future<void> discard() async {
    try {
      await _recorder.cancel();
    } catch (_) {
      await _recorder.stop();
    }
    if (_fileName != null) {
      await _store.deleteAudio(_fileName!);
    }
    await WakelockPlus.disable();
    _resetSession();
    notifyListeners();
  }

  void _resetSession() {
    _clock?.cancel();
    _ampSub?.cancel();
    _watch.reset();
    elapsed = Duration.zero;
    state = CaptureState.idle;
    liveWaveform.clear();
    _capturedWaveform.clear();
    _fileName = null;
    _startedAt = null;
  }

  void _startClock() {
    _clock?.cancel();
    elapsed = _watch.elapsed;
    notifyListeners();
    _clock = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (state != CaptureState.recording) return;
      elapsed = _watch.elapsed;
      notifyListeners();
    });
  }

  Future<void> _listenAmplitude() async {
    await _ampSub?.cancel();
    _ampSub = _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 80))
        .listen((amp) {
      final sample = normalizeDb(amp.current);
      _capturedWaveform.add(sample);
      if (_capturedWaveform.length > 12000) {
        final reduced = downsampleWaveform(_capturedWaveform, 4000);
        _capturedWaveform
          ..clear()
          ..addAll(reduced);
      }
      final next = appendLiveSample(liveWaveform, sample);
      liveWaveform
        ..clear()
        ..addAll(next);
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    _ampSub?.cancel();
    _recorder.dispose();
    WakelockPlus.disable();
    super.dispose();
  }
}
