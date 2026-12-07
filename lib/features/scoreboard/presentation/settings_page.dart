import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/preferences.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import 'scoreboard_widgets.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final settings = ref.watch(preferencesProvider);
    final preferences = ref.read(preferencesProvider.notifier);
    final theme = Theme.of(context);

    Future<void> save(Future<bool> change) async {
      if (await change || !context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.settingsError)));
    }

    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: Text(strings.settings)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: context.palette.boardGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      const LogoMark(size: 48),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.appTitle,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: context.palette.onBoard,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              strings.spectatorHint,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: context.palette.onBoardMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                icon: Icons.palette_outlined,
                title: strings.display,
                subtitle: strings.appearanceHint,
                child: DropdownMenu<ThemeMode>(
                  key: ValueKey(settings.theme),
                  expandedInsets: EdgeInsets.zero,
                  leadingIcon: Icon(switch (settings.theme) {
                    ThemeMode.system => Icons.brightness_auto_outlined,
                    ThemeMode.light => Icons.light_mode_outlined,
                    ThemeMode.dark => Icons.dark_mode_outlined,
                  }),
                  initialSelection: settings.theme,
                  dropdownMenuEntries: [
                    DropdownMenuEntry(
                      value: ThemeMode.system,
                      label: strings.system,
                      leadingIcon: const Icon(Icons.brightness_auto_outlined),
                    ),
                    DropdownMenuEntry(
                      value: ThemeMode.light,
                      label: strings.light,
                      leadingIcon: const Icon(Icons.light_mode_outlined),
                    ),
                    DropdownMenuEntry(
                      value: ThemeMode.dark,
                      label: strings.dark,
                      leadingIcon: const Icon(Icons.dark_mode_outlined),
                    ),
                  ],
                  onSelected: (theme) async {
                    if (theme != null) await save(preferences.setTheme(theme));
                  },
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                icon: Icons.translate,
                title: strings.language,
                subtitle: strings.languageHint,
                child: DropdownMenu<String>(
                  key: ValueKey(settings.language),
                  expandedInsets: EdgeInsets.zero,
                  leadingIcon: const Icon(Icons.language),
                  initialSelection: settings.language,
                  dropdownMenuEntries: const [
                    DropdownMenuEntry(value: 'en', label: 'English'),
                    DropdownMenuEntry(value: 'tr', label: 'Türkçe'),
                  ],
                  onSelected: (code) async {
                    if (code != null) await save(preferences.setLanguage(code));
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
