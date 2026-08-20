import 'package:flutter/material.dart';

import '../theme/clarion_theme.dart';
import 'clarion_mark.dart';
import 'soft_ui.dart';

class EmptyLibrary extends StatelessWidget {
  const EmptyLibrary({super.key, this.searching = false});

  final bool searching;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 120),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: ClarionColors.card,
                shape: BoxShape.circle,
                boxShadow: SoftShadows.raised(dip: 0.8),
              ),
              child: const Center(child: ClarionMark(size: 42)),
            ),
            const SizedBox(height: 22),
            Text(
              searching ? 'No matching notes' : 'Your booth is empty',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: ClarionColors.inkStrong,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              searching
                  ? 'Try another title, or clear the search.'
                  : 'Tap Record and capture a thought, meeting, or melody. Clarion keeps it on this device.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ClarionColors.muted,
                height: 1.45,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
