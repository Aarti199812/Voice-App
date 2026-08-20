import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/voice_note.dart';
import '../state/library_controller.dart';
import '../state/settings_controller.dart';
import '../theme/clarion_theme.dart';
import '../widgets/clarion_mark.dart';
import '../widgets/soft_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final count = context.watch<LibraryController>().notes.length;

    return Scaffold(
      backgroundColor: ClarionColors.canvas,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: ClarionColors.card,
              borderRadius: BorderRadius.circular(24),
              boxShadow: SoftShadows.raised(dip: 0.6),
            ),
            child: const Row(
              children: [
                ClarionMark(size: 42),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Clarion',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: ClarionColors.inkStrong,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Crystal-clear voice notes, kept on this device.',
                        style: TextStyle(color: ClarionColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SectionLabel('Capture'),
          const SizedBox(height: 10),
          ...RecordQuality.values.map((quality) {
            final selected = settings.quality == quality;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: selected ? const Color(0xFFD7EAF7) : ClarionColors.card,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => settings.setQuality(quality),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          selected
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          color: selected ? ClarionColors.accent : ClarionColors.muted,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                quality.label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: ClarionColors.inkStrong,
                                ),
                              ),
                              Text(
                                quality.subtitle,
                                style: const TextStyle(
                                  color: ClarionColors.muted,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          SwitchListTile(
            value: settings.echoCancel,
            onChanged: settings.setEchoCancel,
            title: const Text('Echo cancellation'),
            subtitle: const Text('Reduces room bounce on supported devices'),
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          SwitchListTile(
            value: settings.noiseSuppress,
            onChanged: settings.setNoiseSuppress,
            title: const Text('Noise suppression'),
            subtitle: const Text('Softens fans, traffic, and hiss'),
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          SwitchListTile(
            value: settings.autoStart,
            onChanged: settings.setAutoStart,
            title: const Text('Start recording immediately'),
            subtitle: const Text('Open Studio and capture without an extra tap'),
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          const SizedBox(height: 16),
          const _SectionLabel('Library'),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            leading: const Icon(Icons.library_music_outlined, color: ClarionColors.ink),
            title: const Text('Saved notes'),
            trailing: Text(
              '$count',
              style: const TextStyle(
                color: ClarionColors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Recordings stay in app storage. Clarion does not upload audio.',
            style: TextStyle(color: ClarionColors.muted, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: ClarionColors.muted,
        fontSize: 12,
        letterSpacing: 1.4,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
