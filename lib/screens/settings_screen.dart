import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/voice_note.dart';
import '../state/library_controller.dart';
import '../state/settings_controller.dart';
import '../theme/clarion_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final count = context.watch<LibraryController>().notes.length;

    return Scaffold(
      backgroundColor: ClarionColors.canvas,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: ClarionColors.canvas,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const _SectionLabel('Capture'),
          _Group(
            children: [
              ...RecordQuality.values.map((quality) {
                final selected = settings.quality == quality;
                return ListTile(
                  onTap: () => settings.setQuality(quality),
                  title: Text(quality.label),
                  subtitle: Text(quality.subtitle),
                  trailing: selected
                      ? const Icon(CupertinoIcons.checkmark, color: ClarionColors.accent)
                      : null,
                );
              }),
            ],
          ),
          const SizedBox(height: 18),
          _Group(
            children: [
              SwitchListTile(
                value: settings.echoCancel,
                onChanged: settings.setEchoCancel,
                title: const Text('Echo cancellation'),
                subtitle: const Text('Reduces room bounce on supported devices'),
              ),
              SwitchListTile(
                value: settings.noiseSuppress,
                onChanged: settings.setNoiseSuppress,
                title: const Text('Noise suppression'),
                subtitle: const Text('Softens fans, traffic, and hiss'),
              ),
              SwitchListTile(
                value: settings.autoStart,
                onChanged: settings.setAutoStart,
                title: const Text('Start recording immediately'),
                subtitle: const Text('Open the app and capture without an extra tap'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const _SectionLabel('Library'),
          _Group(
            children: [
              ListTile(
                leading: const Icon(CupertinoIcons.mic, color: ClarionColors.ink),
                title: const Text('Saved recordings'),
                trailing: Text(
                  '$count',
                  style: const TextStyle(
                    color: ClarionColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'Recordings stay in app storage. Clarion does not upload audio.',
              style: TextStyle(color: ClarionColors.muted, height: 1.4),
            ),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: ClarionColors.muted,
          fontSize: 12,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: children),
    );
  }
}
