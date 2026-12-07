import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/scoreboard.dart';
import 'board_labels.dart';

class ScoreCard extends StatelessWidget {
  const ScoreCard({required this.board, super.key});

  final MatchBoard board;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final theme = Theme.of(context).textTheme;
    final state = board.state;
    final localTime = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(state.updatedAt.toLocal()),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xff12362c),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: const Color(0xff37604e)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
          child: Column(
            children: [
              DecoratedBox(
                decoration: const ShapeDecoration(
                  color: Color(0xffe7f197),
                  shape: StadiumBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Text(
                    phaseLabel(text, state.phase),
                    style: theme.labelLarge?.copyWith(
                      color: const Color(0xff1b351e),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Semantics(
                label: text.scoreSummary(
                  board.home,
                  state.homeScore,
                  board.away,
                  state.awayScore,
                ),
                excludeSemantics: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _ScoreSide(
                        label: text.home,
                        team: board.home,
                        score: state.homeScore,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 32,
                      ),
                      child: Text(
                        text.vs,
                        style: theme.labelMedium?.copyWith(
                          color: const Color(0xffb7cebb),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _ScoreSide(
                        label: text.away,
                        team: board.away,
                        score: state.awayScore,
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 20, bottom: 12),
                child: Divider(color: Color(0xff416557)),
              ),
              Text(
                text.lastUpdated(localTime),
                textAlign: TextAlign.center,
                style: theme.bodySmall?.copyWith(
                  color: const Color(0xffc1d8cb),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreSide extends StatelessWidget {
  const _ScoreSide({
    required this.label,
    required this.team,
    required this.score,
  });

  final String label;
  final String team;
  final int score;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.labelLarge?.copyWith(color: const Color(0xffc1d8cb)),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '$score',
            style: theme.displayLarge?.copyWith(
              color: const Color(0xfffaf9e8),
              fontWeight: FontWeight.w800,
              fontSize: 76,
              height: 1.03,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          team,
          textAlign: TextAlign.center,
          style: theme.titleMedium?.copyWith(
            color: const Color(0xfffaf9e8),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
