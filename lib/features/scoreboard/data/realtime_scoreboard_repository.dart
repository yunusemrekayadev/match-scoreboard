import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../domain/scoreboard.dart';
import '../domain/scoreboard_repository.dart';

class RealtimeScoreboardRepository implements ScoreboardRepository {
  RealtimeScoreboardRepository(this._auth, this._database, this.matchId)
    : _match = _database.ref('matches/$matchId');

  final FirebaseAuth _auth;
  final FirebaseDatabase _database;
  final String matchId;
  final DatabaseReference _match;
  bool _connected = false;

  @override
  bool get isDemo => false;

  @override
  Stream<MatchBoard?> watchBoard() => _match.onValue.map((event) {
    final data = event.snapshot.value;
    if (data == null) return null;
    if (data
        case {
          'home': final String home,
          'away': final String away,
          'state': final Object state,
        }
        when home.trim().isNotEmpty && away.trim().isNotEmpty) {
      return MatchBoard(home: home, away: away, state: decodeState(state));
    }
    throw const BoardException(BoardIssue.invalid);
  });

  @override
  Stream<bool> watchConnection() =>
      _database.ref('.info/connected').onValue.map((event) {
        return _connected = event.snapshot.value == true;
      }).distinct();

  @override
  Stream<String?> watchUser() =>
      _auth.authStateChanges().map((user) => user?.uid).distinct();

  @override
  Stream<bool> watchOfficial(String userId) => _database
      .ref('officials/$matchId/$userId')
      .onValue
      .map((event) => event.snapshot.value == true)
      .distinct();

  @override
  Future<BoardResult> signIn(String email, String password) => _result(
    () async {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    },
  );

  @override
  Future<BoardResult> signOut() => _result(_auth.signOut);

  @override
  Future<BoardResult> apply(MatchAction action, int expectedRevision) =>
      _result(() async {
        if (!_connected) throw const BoardException(BoardIssue.offline);
        if (_auth.currentUser == null) {
          throw const BoardException(BoardIssue.forbidden);
        }
        final stateRef = _match.child('state');
        // Keep a listener on the exact transaction path while the SDK retries.
        final ready = Completer<void>();
        final listener = stateRef.onValue.listen(
          (_) {
            if (!ready.isCompleted) ready.complete();
          },
          onError: (Object error, StackTrace stack) {
            if (!ready.isCompleted) ready.completeError(error, stack);
          },
        );
        try {
          await ready.future.timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw const BoardException(BoardIssue.unavailable),
          );
          if (!_connected) throw const BoardException(BoardIssue.offline);
          await _transact(stateRef, action, expectedRevision);
        } finally {
          await listener.cancel();
        }
      });

  Future<void> _transact(
    DatabaseReference stateRef,
    MatchAction action,
    int expectedRevision,
  ) async {
    BoardIssue reason = BoardIssue.conflict;
    final result = await stateRef.runTransaction((value) {
      if (value == null) return Transaction.abort();
      try {
        final current = decodeState(value);
        if (current.revision != expectedRevision) {
          reason = BoardIssue.conflict;
          return Transaction.abort();
        }
        final next = current.apply(action, current.updatedAt);
        return Transaction.success(<String, Object>{
          'phase': next.phase.name,
          'homeScore': next.homeScore,
          'awayScore': next.awayScore,
          'revision': next.revision,
          'updatedAt': ServerValue.timestamp,
        });
      } on BoardException catch (error) {
        reason = error.issue;
        return Transaction.abort();
      }
    }, applyLocally: false);
    if (!result.committed) throw BoardException(reason);
  }

  Future<BoardResult> _result(Future<void> Function() operation) async {
    try {
      await operation();
      return const Applied();
    } on BoardException catch (error) {
      return Rejected(error.issue);
    } on FirebaseException catch (error) {
      return Rejected(switch (error.code) {
        'invalid-credential' ||
        'invalid-login-credentials' ||
        'user-not-found' ||
        'wrong-password' ||
        'invalid-email' => BoardIssue.credentials,
        'permission-denied' || 'permission_denied' => BoardIssue.forbidden,
        'network-request-failed' || 'disconnected' => BoardIssue.offline,
        _ => BoardIssue.unavailable,
      });
    }
  }
}

MatchState decodeState(Object? data) {
  if (data
      case {
        'phase': final String phase,
        'homeScore': final int home,
        'awayScore': final int away,
        'revision': final int revision,
        'updatedAt': final int timestamp,
      }
      when home >= 0 &&
          home <= 99 &&
          away >= 0 &&
          away <= 99 &&
          revision >= 0 &&
          timestamp >= 0 &&
          timestamp <= 8640000000000000) {
    final knownPhase = MatchPhase.values.where((value) => value.name == phase);
    if (knownPhase.isNotEmpty) {
      return MatchState(
        phase: knownPhase.first,
        homeScore: home,
        awayScore: away,
        revision: revision,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(timestamp, isUtc: true),
      );
    }
  }
  throw const BoardException(BoardIssue.invalid);
}
