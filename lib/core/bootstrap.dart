import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

import '../features/scoreboard/data/demo_scoreboard_repository.dart';
import '../features/scoreboard/data/realtime_scoreboard_repository.dart';
import '../features/scoreboard/domain/scoreboard.dart';
import '../features/scoreboard/domain/scoreboard_repository.dart';

Future<ScoreboardRepository> bootstrapRepository() async {
  const mode = String.fromEnvironment(
    'SCOREBOARD_BACKEND',
    defaultValue: 'demo',
  );
  if (mode == 'demo') return DemoScoreboardRepository();
  if (mode != 'emulator' && mode != 'firebase') {
    throw const BoardException(BoardIssue.invalid);
  }

  const matchId = String.fromEnvironment(
    'MATCH_ID',
    defaultValue: 'community-cup',
  );
  if (!RegExp(r'^[a-z0-9][a-z0-9-]{0,63}$').hasMatch(matchId)) {
    throw const BoardException(BoardIssue.invalid);
  }

  final emulator = mode == 'emulator';
  final ios = defaultTargetPlatform == TargetPlatform.iOS;
  const host = String.fromEnvironment(
    'FIREBASE_EMULATOR_HOST',
    defaultValue: '127.0.0.1',
  );
  const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  const key = String.fromEnvironment('FIREBASE_API_KEY');
  const sender = String.fromEnvironment('FIREBASE_SENDER_ID');
  const databaseUrl = String.fromEnvironment('FIREBASE_DATABASE_URL');
  final appId = ios
      ? const String.fromEnvironment('FIREBASE_IOS_APP_ID')
      : const String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
  if (!emulator &&
      ([projectId, key, sender, appId].any((value) => value.isEmpty) ||
          !databaseUrl.startsWith('https://'))) {
    throw const BoardException(BoardIssue.invalid);
  }

  final app = Firebase.apps.isEmpty
      ? await Firebase.initializeApp(
          options: FirebaseOptions(
            apiKey: emulator ? 'demo-match-scoreboard-key' : key,
            appId: emulator
                ? '1:123456789:${ios ? 'ios' : 'android'}:0000000000000000'
                : appId,
            messagingSenderId: emulator ? '123456789' : sender,
            projectId: emulator ? 'demo-match-scoreboard' : projectId,
            databaseURL: emulator
                ? Uri(
                    scheme: 'http',
                    host: host,
                    port: 9000,
                    path: '/',
                    queryParameters: {
                      'ns': 'demo-match-scoreboard-default-rtdb',
                    },
                  ).toString()
                : databaseUrl,
          ),
        )
      : Firebase.app();
  final auth = FirebaseAuth.instanceFor(app: app);
  final database = FirebaseDatabase.instanceFor(app: app);

  if (emulator) {
    await auth.useAuthEmulator(host, 9099, automaticHostMapping: false);
  }
  database.setPersistenceEnabled(true);
  return RealtimeScoreboardRepository(auth, database, matchId);
}
