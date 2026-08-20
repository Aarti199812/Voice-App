import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/library_screen.dart';
import 'theme/clarion_theme.dart';

class ClarionApp extends StatelessWidget {
  const ClarionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clarion',
      debugShowCheckedModeBanner: false,
      theme: ClarionTheme.dark,
      home: const LibraryScreen(),
      builder: (context, child) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: ClarionColors.ink,
            systemNavigationBarIconBrightness: Brightness.light,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
