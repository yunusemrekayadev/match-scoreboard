import 'package:flutter_test/flutter_test.dart';
import 'package:match_scoreboard/features/scoreboard/data/demo_scoreboard_repository.dart';
import 'package:match_scoreboard/features/scoreboard/data/realtime_scoreboard_repository.dart';
import 'package:match_scoreboard/features/scoreboard/domain/scoreboard.dart';

void main() {
  final time = DateTime.utc(2026, 1, 1, 12);
  MatchState state({MatchPhase phase = MatchPhase.firstHalf, int home = 1}) =>
      MatchState(
        phase: phase,
        homeScore: home,
        awayScore: 0,
        revision: 0,
        updatedAt: time,
      );

  test(
    'advancing all five phases preserves scores and locks a finished match',
    () {
      var current = state(phase: MatchPhase.scheduled, home: 0);
      for (final phase in MatchPhase.values.skip(1)) {
        current = current.apply(const MoveToNextPhase(), time);
        expect(current.phase, phase);
        expect(current.revision, phase.index);
        expect(current.homeScore, 0);
      }
      expect(
        () => current.apply(const MoveToNextPhase(), time),
        throwsA(isA<BoardException>()),
      );
    },
  );

  test('a single valid goal or correction increments revision, including in the second half', () {
    final goal = state(phase: MatchPhase.secondHalf)
        .apply(const ChangeGoal(Side.away), time);
    expect(goal.awayScore, 1);
    expect(goal.homeScore, 1);
    final correction = goal.apply(
      const ChangeGoal(Side.home, correction: true),
      time,
    );
    expect(correction.homeScore, 0);
    expect(correction.awayScore, 1);
    expect(correction.revision, 2);
    expect(correction.updatedAt, time);
  });

  test('goal bounds and pause phases reject scoring', () {
    for (final phase in [
      MatchPhase.scheduled,
      MatchPhase.halfTime,
      MatchPhase.finished,
    ]) {
      expect(
        () => state(phase: phase).apply(const ChangeGoal(Side.home), time),
        throwsA(isA<BoardException>()),
      );
    }
    expect(
      () => state(home: 99).apply(const ChangeGoal(Side.home), time),
      throwsA(isA<BoardException>()),
    );
    expect(
      () =>
          state(home: 0)
              .apply(const ChangeGoal(Side.home, correction: true), time),
      throwsA(isA<BoardException>()),
    );
  });

  test('decoding accepts the RTDB state format and rejects unknown or invalid values', () {
    final stateJson = <String, Object>{
      'phase': 'halfTime',
      'homeScore': 4,
      'awayScore': 2,
      'revision': 3,
      'updatedAt': time.millisecondsSinceEpoch,
    };
    expect(decodeState(stateJson).phase, MatchPhase.halfTime);
    expect(decodeState(stateJson).updatedAt, time);
    for (final bad in [
      {...stateJson, 'phase': 'extraTime'},
      {...stateJson, 'homeScore': '4'},
      {...stateJson, 'awayScore': -1},
      {...stateJson, 'updatedAt': -1},
    ]) {
      expect(() => decodeState(bad), throwsA(isA<BoardException>()));
    }
  });

  test('demo protects guest writes and rejects repeat submissions from a stale revision', () async {
    final repo = DemoScoreboardRepository(clock: () => time);
    const action = ChangeGoal(Side.home);
    expect(
      (await repo.apply(action, 0) as Rejected).issue,
      BoardIssue.forbidden,
    );
    final update = expectLater(
      repo.watchBoard().take(2),
      emitsInOrder([
        predicate<MatchBoard>((board) => board.state.homeScore == 1),
        predicate<MatchBoard>((board) => board.state.homeScore == 2),
      ]),
    );
    await repo.signIn('', '');
    expect(await repo.apply(action, 0), isA<Applied>());
    expect(
      (await repo.apply(action, 0) as Rejected).issue,
      BoardIssue.conflict,
    );
    await update;
    await repo.signOut();
    expect(await repo.watchUser().first, isNull);
  });
}
