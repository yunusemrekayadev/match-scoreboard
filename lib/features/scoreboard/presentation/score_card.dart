import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/scoreboard.dart';
import 'scoreboard_widgets.dart';

class ScoreCard extends StatelessWidget {
  const ScoreCard({required this.board, super.key});

  final MatchBoard board;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final theme = Theme.of(context).textTheme;
    final palette = context.palette;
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
          gradient: palette.boardGradient,
          borderRadius: BorderRadius.circular(32),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: CustomPaint(
            painter: _PitchPainter(palette.boardLine),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              child: Column(
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (state.phase.allowsGoals) const LiveBadge(),
                      PhaseChip(phase: state.phase, onBoard: true),
                    ],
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
                            crest: palette.homeCrest,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 92),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: palette.boardLine,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              text.vs,
                              style: theme.labelMedium?.copyWith(
                                color: palette.onBoardMuted,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: _ScoreSide(
                            label: text.away,
                            team: board.away,
                            score: state.awayScore,
                            crest: palette.awayCrest,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      color: Colors.black.withValues(alpha: 0.22),
                      shape: const StadiumBorder(),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 15,
                            color: palette.onBoardMuted,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              text.lastUpdated(localTime),
                              textAlign: TextAlign.center,
                              style: theme.bodySmall?.copyWith(
                                color: palette.onBoardMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
    required this.crest,
  });

  final String label;
  final String team;
  final int score;
  final Color crest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final palette = context.palette;
    return Column(
      children: [
        TeamCrest(team: team, color: crest, size: 52),
        const SizedBox(height: 8),
        Text(
          Localizations.localeOf(context).languageCode == 'tr'
              ? label.replaceAll('i', 'İ').toUpperCase()
              : label.toUpperCase(),
          textAlign: TextAlign.center,
          style: theme.labelSmall?.copyWith(
            color: palette.onBoardMuted,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '$score',
            style: theme.displayLarge?.copyWith(
              color: palette.onBoard,
              fontWeight: FontWeight.w900,
              fontSize: 80,
              height: 1.05,
              letterSpacing: -2,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          team,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.titleMedium?.copyWith(
            color: palette.onBoard,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

/// Draws faint halfway-line and centre-circle markings behind the score.
class _PitchPainter extends CustomPainter {
  const _PitchPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final center = Offset(size.width / 2, size.height * 0.52);
    canvas
      ..drawLine(
        Offset(size.width / 2, 0),
        Offset(size.width / 2, size.height),
        line,
      )
      ..drawCircle(center, size.shortestSide * 0.26, line);
    final box = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final boxHeight = size.height * 0.46;
    final top = (size.height - boxHeight) / 2;
    canvas
      ..drawRect(Rect.fromLTWH(-2, top, size.width * 0.1, boxHeight), box)
      ..drawRect(
        Rect.fromLTWH(size.width * 0.9 + 2, top, size.width * 0.1, boxHeight),
        box,
      );
  }

  @override
  bool shouldRepaint(_PitchPainter oldDelegate) => oldDelegate.color != color;
}
