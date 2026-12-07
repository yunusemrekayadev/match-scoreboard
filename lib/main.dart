import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/bootstrap.dart';
import 'core/preferences.dart';
import 'features/scoreboard/presentation/scoreboard_providers.dart';
import 'l10n/app_localizations.dart';
import 'scoreboard_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await Preferences.load();
  try {
    final repository = await bootstrapRepository();
    runApp(
      ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(repository),
          storedSettingsProvider.overrideWithValue(settings),
        ],
        child: const ScoreboardApp(),
      ),
    );
  } on Exception {
    runApp(
      MaterialApp(
        locale: Locale(settings.language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const _StartupFailure(),
      ),
    );
  }
}

class _StartupFailure extends StatelessWidget {
  const _StartupFailure();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(AppLocalizations.of(context)!.startupError),
      ),
    ),
  );
}
