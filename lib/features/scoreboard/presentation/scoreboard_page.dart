import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import 'board_labels.dart';
import 'referee_panel.dart';
import 'score_card.dart';
import 'scoreboard_providers.dart';

class ScoreboardPage extends ConsumerWidget {
  const ScoreboardPage({this.refereeDesk = false, super.key});

  final bool refereeDesk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context)!;
    final board = ref.watch(boardProvider);
    final connection = ref.watch(connectionProvider);
    final demo = ref.watch(repositoryProvider).isDemo;
    final card = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!refereeDesk)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(
              text.spectator,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        board.when(
          loading: () => Semantics(
            label: text.loading,
            child: const LinearProgressIndicator(),
          ),
          error: (error, _) => Column(
            children: [
              Text(issueLabel(text, issueOf(error))),
              TextButton(
                onPressed: () => ref.invalidate(boardProvider),
                child: Text(text.retry),
              ),
            ],
          ),
          data: (value) => value == null
              ? Text(
                  connection.asData?.value == false
                      ? text.waitingForConnection
                      : text.missingMatch,
                )
              : ScoreCard(board: value),
        ),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(
                demo
                    ? Icons.science_outlined
                    : connection.asData?.value == true
                    ? Icons.wifi
                    : Icons.wifi_off,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
              Text(
                demo
                    ? text.demo
                    : switch (connection.asData?.value) {
                        true => text.connected,
                        false when board.asData?.value != null =>
                          text.disconnected,
                        _ => text.waitingForConnection,
                      },
              ),
            ],
          ),
        ),
      ],
    );
    final controls = RefereePanel(board: board.asData?.value);
    return Scaffold(
      appBar: AppBar(
        title: Text(refereeDesk ? text.refereeDesk : text.appTitle),
        actions: [
          IconButton(
            tooltip: text.settings,
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: refereeDesk ? 1050 : 660),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                child: refereeDesk && constraints.maxWidth >= 840
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: card),
                          const SizedBox(width: 28),
                          Expanded(child: controls),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          card,
                          const SizedBox(height: 26),
                          if (refereeDesk)
                            controls
                          else
                            OutlinedButton.icon(
                              onPressed: () => context.push('/referee'),
                              icon: const Icon(Icons.sports),
                              label: Text(text.openReferee),
                            ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
