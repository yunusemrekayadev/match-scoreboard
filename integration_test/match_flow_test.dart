import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:match_scoreboard/main.dart' as app;

Future<void> waitFor(WidgetTester tester, Finder target) async {
  final deadline = Stopwatch()..start();
  while (target.evaluate().isEmpty &&
      deadline.elapsed < const Duration(seconds: 18)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(target, findsOneWidget);
}

Future<void> tap(WidgetTester tester, Finder target) async {
  await waitFor(tester, target);
  await tester.ensureVisible(target);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(target);
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const mode = String.fromEnvironment(
    'SCOREBOARD_BACKEND',
    defaultValue: 'demo',
  );
  if (mode == 'emulator') {
    testWidgets(
      'assigned referee scores, signs out, and the spectator sees the committed score offline',
      (tester) async {
        await app.main();
        await waitFor(tester, find.text('Northbridge'));
        await FirebaseAuth.instance.signOut();
        await waitFor(tester, find.text('Live connection'));
        await tap(tester, find.text('Open referee desk'));
        await waitFor(tester, find.byKey(const Key('referee-email')));
        await tester.enterText(
          find.byKey(const Key('referee-email')),
          'referee@example.test',
        );
        await tester.enterText(
          find.byKey(const Key('referee-password')),
          'match-demo-only',
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pump(const Duration(milliseconds: 400));
        await tap(tester, find.text('Sign in'));
        await waitFor(tester, find.text('Score controls'));

        final addHome = find.byKey(const Key('add-home'));
        await tap(tester, addHome);
        await waitFor(tester, find.text('2'));

        await tap(tester, find.text('Sign out'));
        await waitFor(tester, find.text('Sign in'));
        expect(addHome, findsNothing);
        await tap(tester, find.byTooltip('Back'));
        await waitFor(tester, find.text('Spectator view'));
        expect(find.text('2'), findsOneWidget);

        final database = FirebaseDatabase.instance;
        await database.goOffline();
        await waitFor(
          tester,
          find.text('Offline · Showing the last available score'),
        );
        expect(find.text('2'), findsOneWidget);
        await database.goOnline();
        await waitFor(tester, find.text('Live connection'));
      },
    );
  } else {
    testWidgets(
      'demo scoring changes the spectator board and advances the match',
      (tester) async {
        await app.main();
        await waitFor(tester, find.text('Spectator view'));
        await tap(tester, find.text('Open referee desk'));
        await tap(tester, find.text('Open demo controls'));
        await tap(tester, find.byKey(const Key('add-home')));
        await waitFor(tester, find.text('2'));
        await tap(tester, find.byKey(const Key('advance-phase')));
        await waitFor(tester, find.text('Half-time'));
        await tap(tester, find.byTooltip('Back'));
        await waitFor(tester, find.text('Spectator view'));
        expect(find.text('2'), findsOneWidget);
        expect(find.text('Half-time'), findsOneWidget);
      },
    );
  }
}
