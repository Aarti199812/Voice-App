import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/library_controller.dart';
import '../state/player_controller.dart';
import '../state/recorder_controller.dart';
import '../state/settings_controller.dart';
import '../theme/clarion_theme.dart';
import '../utils/formatters.dart';
import '../widgets/record_button.dart';
import '../widgets/waveform.dart';

class RecorderScreen extends StatefulWidget {
  const RecorderScreen({super.key});

  @override
  State<RecorderScreen> createState() => _RecorderScreenState();
}

class _RecorderScreenState extends State<RecorderScreen> {
  var _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final settings = context.read<SettingsController>();
    final recorder = context.read<RecorderController>();
    await context.read<PlayerController>().stop();
    if (!settings.autoStart) return;
    final started = await recorder.start();
    if (!started && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(recorder.error ?? 'Microphone permission denied')),
      );
    }
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    final recorder = context.read<RecorderController>();
    if (!recorder.isActive) {
      if (mounted) Navigator.pop(context);
      return;
    }
    final result = await recorder.stop();
    if (!mounted) return;
    if (result == null) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(recorder.error ?? 'Could not save recording')),
      );
      return;
    }
    final note = await context.read<LibraryController>().addRecording(result);
    if (!mounted) return;
    Navigator.pop(context, note);
  }

  Future<void> _discard() async {
    final recorder = context.read<RecorderController>();
    if (recorder.isActive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Discard recording?'),
            content: const Text('This take will be deleted and cannot be recovered.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Keep'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Discard'),
              ),
            ],
          );
        },
      );
      if (confirmed != true || !mounted) return;
      await recorder.discard();
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _onPop(bool didPop, Object? result) async {
    if (didPop) return;
    await _discard();
  }

  @override
  Widget build(BuildContext context) {
    final recorder = context.watch<RecorderController>();
    final settings = context.watch<SettingsController>();

    return PopScope(
      canPop: !recorder.isActive,
      onPopInvokedWithResult: _onPop,
      child: Scaffold(
        backgroundColor: ClarionColors.ink,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: _discard,
                      icon: const Icon(Icons.close_rounded),
                    ),
                    const Expanded(
                      child: Text(
                        'Studio',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ),
                    Text(
                      settings.quality.label,
                      style: const TextStyle(
                        color: ClarionColors.goldSoft,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
                const Spacer(),
                Text(
                  formatClock(recorder.elapsed),
                  style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 1.5,
                    color: ClarionColors.cream,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  recorder.state == CaptureState.paused
                      ? 'Paused'
                      : recorder.state == CaptureState.recording
                          ? 'Listening'
                          : 'Ready when you are',
                  style: TextStyle(
                    color: recorder.state == CaptureState.recording
                        ? ClarionColors.record
                        : ClarionColors.muted,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 36),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
                  decoration: BoxDecoration(
                    color: ClarionColors.panel,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: ClarionColors.line),
                  ),
                  child: WaveformView(
                    samples: recorder.liveWaveform,
                    height: 88,
                    progress: 1,
                    color: ClarionColors.line,
                    playedColor: recorder.state == CaptureState.paused
                        ? ClarionColors.muted
                        : ClarionColors.gold,
                  ),
                ),
                const Spacer(),
                if (recorder.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      recorder.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: ClarionColors.danger),
                    ),
                  ),
                RecordButton(
                  state: recorder.state,
                  onPressed: () async {
                    if (recorder.state == CaptureState.idle) {
                      final started = await recorder.start();
                      if (!started && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(recorder.error ?? 'Could not record'),
                          ),
                        );
                      }
                    } else {
                      await recorder.togglePause();
                    }
                  },
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _discard,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ClarionColors.cream,
                          side: const BorderSide(color: ClarionColors.line),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('Discard'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: recorder.isActive && !_busy ? _save : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: ClarionColors.gold,
                          foregroundColor: ClarionColors.ink,
                          disabledBackgroundColor: ClarionColors.panelStrong,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
