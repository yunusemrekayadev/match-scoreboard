import 'dart:async';

import '../domain/scoreboard.dart';
import '../domain/scoreboard_repository.dart';

class DemoScoreboardRepository implements ScoreboardRepository {
  DemoScoreboardRepository({DateTime Function()? clock, this.connected = true})
    : _clock = clock ?? DateTime.now {
    _board = MatchBoard(
      home: 'Northbridge',
      away: 'Harbour Town',
      state: MatchState(
        phase: MatchPhase.firstHalf,
        homeScore: 1,
        awayScore: 0,
        revision: 0,
        updatedAt: _clock(),
      ),
    );
  }

  final bool connected;
  final DateTime Function() _clock;
  late MatchBoard _board;
  String? _user;

  final _boards = StreamController<MatchBoard>.broadcast(sync: true);
  final _users = StreamController<String?>.broadcast(sync: true);

  @override
  bool get isDemo => true;

  @override
  Stream<MatchBoard> watchBoard() => _observe(() => _board, _boards.stream);

  @override
  Stream<String?> watchUser() => _observe(() => _user, _users.stream);

  @override
  Stream<bool> watchConnection() => Stream.value(connected);

  @override
  Stream<bool> watchOfficial(String userId) => Stream.value(userId == 'demo');

  @override
  Future<BoardResult> signIn(String email, String password) async {
    _user = 'demo';
    _users.add(_user);
    return const Applied();
  }

  @override
  Future<BoardResult> signOut() async {
    _user = null;
    _users.add(null);
    return const Applied();
  }

  @override
  Future<BoardResult> apply(MatchAction action, int expectedRevision) async {
    if (!connected) return const Rejected(BoardIssue.offline);
    if (_user == null) return const Rejected(BoardIssue.forbidden);
    if (_board.state.revision != expectedRevision) {
      return const Rejected(BoardIssue.conflict);
    }
    try {
      _board = MatchBoard(
        home: _board.home,
        away: _board.away,
        state: _board.state.apply(action, _clock()),
      );
      _boards.add(_board);
      return const Applied();
    } on BoardException catch (error) {
      return Rejected(error.issue);
    }
  }

  Stream<T> _observe<T>(T Function() current, Stream<T> updates) =>
      Stream<T>.multi((controller) {
        final subscription = updates.listen(controller.add);
        controller
          ..onCancel = subscription.cancel
          ..add(current());
      });
}
