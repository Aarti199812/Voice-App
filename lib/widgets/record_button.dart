import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/recorder_controller.dart';
import '../theme/clarion_theme.dart';

class RecordButton extends StatefulWidget {
  const RecordButton({
    super.key,
    required this.state,
    required this.onPressed,
    this.size = 88,
  });

  final CaptureState state;
  final VoidCallback onPressed;
  final double size;

  @override
  State<RecordButton> createState() => _RecordButtonState();
}

class _RecordButtonState extends State<RecordButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant RecordButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
  }

  void _syncPulse() {
    if (widget.state == CaptureState.recording) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recording = widget.state == CaptureState.recording;
    final paused = widget.state == CaptureState.paused;

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final glow = recording ? 10 + (_pulse.value * 14) : 0.0;
        return Container(
          width: widget.size + 18,
          height: widget.size + 18,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: recording
                ? [
                    BoxShadow(
                      color: ClarionColors.record.withOpacity(0.28),
                      blurRadius: glow,
                      spreadRadius: glow * 0.15,
                    ),
                  ]
                : const [],
          ),
          child: child,
        );
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            HapticFeedback.mediumImpact();
            widget.onPressed();
          },
          child: Ink(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFF5A4D), ClarionColors.record],
              ),
              border: Border.all(color: const Color(0x33FFFFFF), width: 2),
            ),
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: paused || recording ? 28 : 58,
                height: paused || recording ? 28 : 58,
                decoration: BoxDecoration(
                  color: ClarionColors.cream,
                  borderRadius: BorderRadius.circular(
                    paused || recording ? 6 : 29,
                  ),
                ),
                child: paused
                    ? const Icon(
                        Icons.play_arrow_rounded,
                        color: ClarionColors.record,
                        size: 22,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
