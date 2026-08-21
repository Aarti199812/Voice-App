import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/clarion_theme.dart';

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
            Icon(
              searching ? CupertinoIcons.search : CupertinoIcons.mic,
              size: 48,
              color: ClarionColors.muted,
            ),
            const SizedBox(height: 18),
            Text(
              searching ? 'No matching recordings' : 'No Recordings',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: ClarionColors.inkStrong,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              searching
                  ? 'Try another title, or clear the search.'
                  : 'Tap the red button to record. Every save stays on this device.',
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
