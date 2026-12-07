import 'scoreboard.dart';

abstract interface class ScoreboardRepository {
  bool get isDemo;

  Stream<MatchBoard?> watchBoard();
  Stream<bool> watchConnection();
  Stream<String?> watchUser();
  Stream<bool> watchOfficial(String userId);

  Future<BoardResult> signIn(String email, String password);
  Future<BoardResult> signOut();
  Future<BoardResult> apply(MatchAction action, int expectedRevision);
}
