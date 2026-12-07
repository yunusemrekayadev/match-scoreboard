enum MatchPhase {
  scheduled,
  firstHalf,
  halfTime,
  secondHalf,
  finished;

  bool get allowsGoals => this == firstHalf || this == secondHalf;

  MatchPhase? get next => switch (this) {
    scheduled => firstHalf,
    firstHalf => halfTime,
    halfTime => secondHalf,
    secondHalf => finished,
    finished => null,
  };
}

enum Side { home, away }

enum BoardIssue {
  offline,
  conflict,
  forbidden,
  invalid,
  unavailable,
  credentials,
}

class BoardException implements Exception {
  const BoardException(this.issue);

  final BoardIssue issue;
}

sealed class BoardResult {
  const BoardResult();
}

final class Applied extends BoardResult {
  const Applied();
}

final class Rejected extends BoardResult {
  const Rejected(this.issue);

  final BoardIssue issue;
}

sealed class MatchAction {
  const MatchAction();
}

final class MoveToNextPhase extends MatchAction {
  const MoveToNextPhase();
}

final class ChangeGoal extends MatchAction {
  const ChangeGoal(this.side, {this.correction = false});

  final Side side;
  final bool correction;
}

class MatchState {
  const MatchState({
    required this.phase,
    required this.homeScore,
    required this.awayScore,
    required this.revision,
    required this.updatedAt,
  });

  final MatchPhase phase;
  final int homeScore;
  final int awayScore;
  final int revision;
  final DateTime updatedAt;

  int score(Side side) => side == Side.home ? homeScore : awayScore;

  MatchState apply(MatchAction action, DateTime now) {
    switch (action) {
      case MoveToNextPhase():
        final next = phase.next;
        if (next == null) throw const BoardException(BoardIssue.invalid);
        return MatchState(
          phase: next,
          homeScore: homeScore,
          awayScore: awayScore,
          revision: revision + 1,
          updatedAt: now,
        );
      case ChangeGoal(:final side, :final correction):
        final nextScore = score(side) + (correction ? -1 : 1);
        if (!phase.allowsGoals || nextScore < 0 || nextScore > 99) {
          throw const BoardException(BoardIssue.invalid);
        }
        return MatchState(
          phase: phase,
          homeScore: side == Side.home ? nextScore : homeScore,
          awayScore: side == Side.away ? nextScore : awayScore,
          revision: revision + 1,
          updatedAt: now,
        );
    }
  }
}

class MatchBoard {
  const MatchBoard({
    required this.home,
    required this.away,
    required this.state,
  });

  final String home;
  final String away;
  final MatchState state;

  String name(Side side) => side == Side.home ? home : away;
}
