import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import 'board_labels.dart';
import 'referee_panel.dart';
import 'score_card.dart';
import 'scoreboard_providers.dart';
import 'scoreboard_widgets.dart';

class ScoreboardPage extends ConsumerWidget {
  const ScoreboardPage({this.refereeDesk = false, super.key});

  final bool refereeDesk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.palette;
    final board = ref.watch(boardProvider);
    final connection = ref.watch(connectionProvider);
    final demo = ref.watch(repositoryProvider).isDemo;
    final online = connection.asData?.value;

    final status = Semantics(
      liveRegion: true,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: StatusPill(
          icon: demo
              ? Icons.science_outlined
              : online == true
              ? Icons.wifi
              : Icons.wifi_off,
          tone: demo
              ? palette.scheduled
              : online == true
              ? Tone(
                  theme.colorScheme.primary,
                  theme.colorScheme.primaryContainer,
                  theme.colorScheme.onPrimaryContainer,
                )
              : palette.warning,
          label: demo
              ? text.demo
              : switch (online) {
                  true => text.connected,
                  false when board.asData?.value != null => text.disconnected,
                  _ => text.waitingForConnection,
                },
        ),
      ),
    );

    final card = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!refereeDesk)
                Text(text.spectator, style: theme.textTheme.headlineSmall),
              Text(
                refereeDesk ? text.refereeDeskHint : text.spectatorHint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        board.when(
          loading: () => Semantics(
            label: text.loading,
            child: const LinearProgressIndicator(),
          ),
          error: (error, _) => Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  FeedbackBanner(message: issueLabel(text, issueOf(error))),
                  TextButton.icon(
                    onPressed: () => ref.invalidate(boardProvider),
                    icon: const Icon(Icons.refresh),
                    label: Text(text.retry),
                  ),
                ],
              ),
            ),
          ),
          data: (value) => value == null
              ? FeedbackBanner(
                  message: online == false
                      ? text.waitingForConnection
                      : text.missingMatch,
                )
              : ScoreCard(board: value),
        ),
        const SizedBox(height: 14),
        status,
      ],
    );
    final controls = RefereePanel(board: board.asData?.value);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: refereeDesk ? 0 : 20,
        title: Row(
          children: [
            if (!refereeDesk) ...[const LogoMark(), const SizedBox(width: 12)],
            Flexible(
              child: Text(
                refereeDesk ? text.refereeDesk : text.appTitle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: text.settings,
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.tune),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: refereeDesk ? 1050 : 660),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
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
                          const SizedBox(height: 24),
                          if (refereeDesk) controls else const _RefereeInvite(),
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

class _RefereeInvite extends StatelessWidget {
  const _RefereeInvite();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return SectionCard(
      icon: Icons.sports,
      title: text.refereeDesk,
      subtitle: text.refereeCardHint,
      child: FilledButton.tonalIcon(
        onPressed: () => context.push('/referee'),
        icon: const Icon(Icons.arrow_forward),
        label: Text(text.openReferee),
      ),
    );
  }
}
