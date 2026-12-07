import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/preferences.dart';
import '../../../l10n/app_localizations.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final settings = ref.watch(preferencesProvider);
    final preferences = ref.read(preferencesProvider.notifier);

    Future<void> save(Future<bool> change) async {
      if (await change || !context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.settingsError)));
    }

    return Scaffold(
      appBar: AppBar(title: Text(strings.settings)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              DropdownMenu<ThemeMode>(
                key: ValueKey(settings.theme),
                expandedInsets: EdgeInsets.zero,
                label: Text(strings.display),
                initialSelection: settings.theme,
                dropdownMenuEntries: [
                  DropdownMenuEntry(
                    value: ThemeMode.system,
                    label: strings.system,
                  ),
                  DropdownMenuEntry(
                    value: ThemeMode.light,
                    label: strings.light,
                  ),
                  DropdownMenuEntry(value: ThemeMode.dark, label: strings.dark),
                ],
                onSelected: (theme) async {
                  if (theme != null) await save(preferences.setTheme(theme));
                },
              ),
              const SizedBox(height: 18),
              DropdownMenu<String>(
                key: ValueKey(settings.language),
                expandedInsets: EdgeInsets.zero,
                label: Text(strings.language),
                initialSelection: settings.language,
                dropdownMenuEntries: const [
                  DropdownMenuEntry(value: 'en', label: 'English'),
                  DropdownMenuEntry(value: 'tr', label: 'Türkçe'),
                ],
                onSelected: (code) async {
                  if (code != null) await save(preferences.setLanguage(code));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
