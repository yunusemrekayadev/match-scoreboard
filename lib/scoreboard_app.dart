import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/preferences.dart';
import 'core/theme.dart';
import 'features/scoreboard/presentation/scoreboard_page.dart';
import 'features/scoreboard/presentation/settings_page.dart';
import 'l10n/app_localizations.dart';

final _routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const ScoreboardPage()),
      GoRoute(
        path: '/referee',
        builder: (_, _) => const ScoreboardPage(refereeDesk: true),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class ScoreboardApp extends ConsumerWidget {
  const ScoreboardApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(preferencesProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      routerConfig: ref.watch(_routerProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale(settings.language),
      theme: scoreboardTheme(Brightness.light),
      darkTheme: scoreboardTheme(Brightness.dark),
      themeMode: settings.theme,
    );
  }
}
