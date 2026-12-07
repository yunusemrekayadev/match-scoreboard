import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:match_scoreboard/features/scoreboard/data/demo_scoreboard_repository.dart';
import 'package:match_scoreboard/features/scoreboard/domain/scoreboard.dart';
import 'package:match_scoreboard/features/scoreboard/presentation/scoreboard_providers.dart';
import 'package:match_scoreboard/scoreboard_app.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class SignedOutRepository extends DemoScoreboardRepository {
  @override
  bool get isDemo => false;
}

Future<void> launch(
  WidgetTester tester,
  DemoScoreboardRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [repositoryProvider.overrideWithValue(repository)],
      child: const ScoreboardApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  testWidgets(
    'a goal, correction and half-time share a single board with spectators',
    (tester) async {
      tester.view.physicalSize = const Size(360, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await launch(tester, DemoScoreboardRepository());
      expect(find.text('Northbridge'), findsOneWidget);
      expect(find.byKey(const Key('add-home')), findsNothing);
      await tap(tester, find.text('Open referee desk'));
      await tap(tester, find.text('Open demo controls'));
      final addHome = find.byKey(const Key('add-home'));
      await tap(tester, addHome);
      expect(find.text('2'), findsOneWidget);
      await tap(tester, find.byKey(const Key('correct-home')));
      expect(find.text('1'), findsOneWidget);
      await tap(tester, find.byKey(const Key('advance-phase')));
      expect(find.text('Half-time'), findsOneWidget);
      expect(tester.widget<FilledButton>(addHome).onPressed, isNull);
      await tap(tester, find.byTooltip('Back'));
      expect(find.text('Spectator view'), findsOneWidget);
      expect(find.text('Half-time'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a final score requires confirmation and locks score editing', (
    tester,
  ) async {
    final repository = DemoScoreboardRepository();
    await repository.signIn('', '');
    await repository.apply(const MoveToNextPhase(), 0);
    await repository.apply(const MoveToNextPhase(), 1);
    await launch(tester, repository);
    await tap(tester, find.text('Open referee desk'));
    final advance = find.byKey(const Key('advance-phase'));
    await tap(tester, advance);
    expect(find.text('End this match?'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(find.text('Second half'), findsOneWidget);
    await tap(tester, advance);
    await tap(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('End match'),
      ),
    );
    expect(find.text('Full-time'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('add-home'))).onPressed,
      isNull,
    );
    expect(advance, findsNothing);
  });

  testWidgets('the latest score stays visible when the database is offline', (
    tester,
  ) async {
    final repository = DemoScoreboardRepository(connected: false);
    await launch(tester, repository);
    await tap(tester, find.text('Open referee desk'));
    await tap(tester, find.text('Open demo controls'));
    expect(
      find.text('Connect to the scoreboard to submit changes.'),
      findsOneWidget,
    );
    expect(find.text('Northbridge'), findsWidgets);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('add-home'))).onPressed,
      isNull,
    );
  });

  testWidgets('Firebase sign-in validates credentials before submitting', (
    tester,
  ) async {
    await launch(tester, SignedOutRepository());
    await tap(tester, find.text('Open referee desk'));
    await tap(tester, find.text('Sign in'));
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(find.text('Score controls'), findsNothing);
  });

  testWidgets('settings switch English and Turkish and both explicit themes', (
    tester,
  ) async {
    await launch(tester, DemoScoreboardRepository());
    await tap(tester, find.byTooltip('Settings'));
    await tap(tester, find.text('System'));
    await tap(tester, find.text('Dark').last);
    final BuildContext page = tester.element(find.text('Settings'));
    expect(Theme.of(page).brightness, Brightness.dark);
    await tap(tester, find.text('Dark'));
    await tap(tester, find.text('Light').last);
    expect(Theme.of(page).brightness, Brightness.light);
    await tap(tester, find.text('English'));
    await tap(tester, find.text('Türkçe').last);
    expect(find.text('Ayarlar'), findsOneWidget);
    await tap(tester, find.byTooltip('Geri'));
    expect(find.text('İzleyici görünümü'), findsOneWidget);
  });
}
