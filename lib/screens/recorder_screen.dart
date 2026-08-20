import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/library_controller.dart';
import '../state/player_controller.dart';
import '../state/recorder_controller.dart';
import '../state/settings_controller.dart';
import '../theme/clarion_theme.dart';
import '../utils/formatters.dart';
import '../widgets/soft_ui.dart';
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

  Future<void> _toggleRecord(RecorderController recorder) async {
    if (recorder.state == CaptureState.idle) {
      final started = await recorder.start();
      if (!started && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(recorder.error ?? 'Could not record')),
        );
      }
      return;
    }
    if (recorder.state == CaptureState.paused) {
      await recorder.togglePause();
    }
  }

  @override
  Widget build(BuildContext context) {
    final recorder = context.watch<RecorderController>();
    final settings = context.watch<SettingsController>();
    final listening = recorder.state == CaptureState.recording;
    final paused = recorder.state == CaptureState.paused;

    return PopScope(
      canPop: !recorder.isActive,
      onPopInvokedWithResult: _onPop,
      child: Scaffold(
        backgroundColor: ClarionColors.canvas,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SoftBackChip(onPressed: _discard),
                const SizedBox(height: 10),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400, maxHeight: 740),
                      child: SoftPlayerCard(
                        title: formatClock(recorder.elapsed),
                        subtitle: paused
                            ? 'Paused'
                            : listening
                                ? 'Listening'
                                : 'Ready when you are',
                        onBack: _discard,
                        onMenu: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Quality · ${settings.quality.label}')),
                          );
                        },
                        spinning: listening,
                        disc: AlbumDisc(
                          spinning: listening,
                          child: ColoredBox(
                            color: const Color(0xFFB9D8F0),
                            child: Padding(
                              padding: const EdgeInsets.all(22),
                              child: WaveformView(
                                samples: recorder.liveWaveform,
                                height: 88,
                                progress: 1,
                                color: Colors.white54,
                                playedColor: listening
                                    ? Colors.white
                                    : ClarionColors.ink.withOpacity(0.45),
                              ),
                            ),
                          ),
                        ),
                        bottom: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                        if (recorder.error != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              recorder.error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: ClarionColors.danger),
                            ),
                          ),
                        SoftControlRow(
                          left: SoftCircleButton(
                            icon: Icons.stop_rounded,
                            onPressed: _discard,
                            size: 62,
                            iconSize: 26,
                            onWater: true,
                          ),
                          center: SoftPlayButton(
                            icon: listening
                                ? Icons.fiber_manual_record
                                : Icons.play_arrow_rounded,
                            onPressed: () => _toggleRecord(recorder),
                          ),
                          right: SoftCircleButton(
                            icon: Icons.pause_rounded,
                            onPressed: listening ? recorder.togglePause : null,
                            size: 62,
                            iconSize: 26,
                            iconColor: listening
                                ? ClarionColors.ink
                                : ClarionColors.muted.withOpacity(0.5),
                            onWater: true,
                          ),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: recorder.isActive && !_busy ? _save : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: ClarionColors.accent,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: Colors.white.withOpacity(0.35),
                              disabledForegroundColor: ClarionColors.muted,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: const Text('Save'),
                          ),
                        ),
                          ],
                        ),
                      ),
                    ),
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
