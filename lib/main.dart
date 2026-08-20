import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'state/library_controller.dart';
import 'state/player_controller.dart';
import 'state/recorder_controller.dart';
import 'state/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
  ]);

  final settings = SettingsController();
  await settings.load();

  final library = LibraryController();
  await library.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: library),
        ChangeNotifierProvider(create: (_) => PlayerController()),
        ChangeNotifierProxyProvider<SettingsController, RecorderController>(
          create: (context) => RecorderController(settings),
          update: (_, nextSettings, previous) =>
              previous!..attachSettings(nextSettings),
        ),
      ],
      child: const ClarionApp(),
    ),
  );
}
