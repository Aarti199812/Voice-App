import 'package:clarion/theme/clarion_theme.dart';
import 'package:clarion/widgets/clarion_mark.dart';
import 'package:clarion/widgets/empty_library.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('empty library shows the booth message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ClarionTheme.light,
        home: const Scaffold(body: EmptyLibrary()),
      ),
    );

    expect(find.text('Your booth is empty'), findsOneWidget);
    expect(find.byType(ClarionMark), findsOneWidget);
  });
}
