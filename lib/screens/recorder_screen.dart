import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state/library_controller.dart';
import '../state/player_controller.dart';
import '../state/recorder_controller.dart';
import '../state/settings_controller.dart';
import '../theme/clarion_theme.dart';
import '../utils/formatters.dart';
import '../widgets/listening_waves.dart';
import 'library_screen.dart';
import 'settings_screen.dart';

class RecorderScreen extends StatefulWidget {
  const RecorderScreen({super.key, this.asHome = false});

  final bool asHome;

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

  double _intensity(List<double> samples) {
    if (samples.isEmpty) return 0.4;
    final take = samples.length > 18 ? samples.sublist(samples.length - 18) : samples;
    return take.reduce((a, b) => a + b) / take.length;
  }

  Future<void> _save() async {
    if (_busy) return;
    final recorder = context.read<RecorderController>();
    if (!recorder.isActive) {
      if (!widget.asHome && mounted) Navigator.pop(context);
      return;
    }
    setState(() => _busy = true);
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
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved · ${note.title}')),
    );
    if (!widget.asHome) {
      Navigator.pop(context, note);
    }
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
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep')),
              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Discard')),
            ],
          );
        },
      );
      if (confirmed != true || !mounted) return;
      await recorder.discard();
    }
    if (!widget.asHome && mounted) Navigator.pop(context);
  }

  Future<void> _onPop(bool didPop, Object? result) async {
    if (didPop) return;
    await _discard();
  }

  Future<void> _toggle(RecorderController recorder) async {
    if (recorder.state == CaptureState.idle) {
      final started = await recorder.start();
      if (!started && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(recorder.error ?? 'Could not record')),
        );
      }
      return;
    }
    await recorder.togglePause();
  }

  @override
  Widget build(BuildContext context) {
    final recorder = context.watch<RecorderController>();
    final listening = recorder.state == CaptureState.recording;
    final paused = recorder.state == CaptureState.paused;
    final status = paused
        ? 'Paused'
        : listening
            ? 'Recording...'
            : 'Tap to record';

    return PopScope(
      canPop: !recorder.isActive,
      onPopInvokedWithResult: _onPop,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: ClarionColors.night,
        ),
        child: Scaffold(
          backgroundColor: ClarionColors.night,
          body: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.15),
                radius: 1.15,
                colors: [Color(0xFF141A32), Color(0xFF070B18)],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: widget.asHome
                              ? () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const SettingsScreen(),
                                    ),
                                  );
                                }
                              : _discard,
                          icon: Icon(
                            widget.asHome ? CupertinoIcons.gear : CupertinoIcons.back,
                            color: Colors.white70,
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            'Voice Recorder',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              PageRouteBuilder<void>(
                                pageBuilder: (_, __, ___) => const LibraryScreen(),
                                transitionsBuilder: (_, animation, __, child) {
                                  return FadeTransition(opacity: animation, child: child);
                                },
                              ),
                            );
                          },
                          icon: const Icon(CupertinoIcons.list_bullet, color: Colors.white70),
                        ),
                      ],
                    ),
                    Expanded(
                      child: ListeningWaves(
                        active: listening,
                        intensity: _intensity(recorder.liveWaveform),
                      ),
                    ),
                    Text(
                      formatClock(recorder.elapsed),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 52,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 8),
                    AnimatedOpacity(
                      opacity: listening ? 1 : 0.7,
                      duration: const Duration(milliseconds: 250),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (listening) ...[
                            const _PulseDot(),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            status,
                            style: TextStyle(
                              color: listening ? const Color(0xFFB9AEFF) : Colors.white54,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (recorder.error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        recorder.error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: ClarionColors.danger),
                      ),
                    ],
                    const SizedBox(height: 36),
                    _ControlBar(
                      state: recorder.state,
                      canSave: recorder.isActive && !_busy,
                      onDiscard: _discard,
                      onToggle: () => _toggle(recorder),
                      onSave: _save,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ControlBar extends StatelessWidget {
  const _ControlBar({
    required this.state,
    required this.canSave,
    required this.onDiscard,
    required this.onToggle,
    required this.onSave,
  });

  final CaptureState state;
  final bool canSave;
  final VoidCallback onDiscard;
  final VoidCallback onToggle;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final recording = state == CaptureState.recording;
    final paused = state == CaptureState.paused;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: BoxDecoration(
        color: ClarionColors.nightBar.withOpacity(0.92),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          _Action(
            icon: CupertinoIcons.xmark,
            label: 'Discard',
            onTap: onDiscard,
          ),
          const Spacer(),
          GestureDetector(
            onTap: onToggle,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: recording || paused
                    ? ClarionColors.pauseBlue
                    : ClarionColors.record,
                shape: BoxShape.circle,
              ),
              child: Icon(
                recording
                    ? CupertinoIcons.pause_fill
                    : paused
                        ? CupertinoIcons.play_fill
                        : Icons.fiber_manual_record,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
          const Spacer(),
          _Action(
            icon: CupertinoIcons.checkmark,
            label: 'Save',
            onTap: canSave ? onSave : null,
          ),
        ],
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.35, end: 1).animate(_pulse),
      child: const SizedBox(
        width: 8,
        height: 8,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Color(0xFFB9AEFF),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            Icon(icon, color: enabled ? Colors.white70 : Colors.white24, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: enabled ? Colors.white70 : Colors.white24,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
