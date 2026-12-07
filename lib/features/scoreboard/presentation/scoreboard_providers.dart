import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/scoreboard.dart';
import '../domain/scoreboard_repository.dart';

final repositoryProvider = Provider<ScoreboardRepository>(
  (ref) => throw StateError('Provide a scoreboard repository at startup.'),
);

final boardProvider = StreamProvider<MatchBoard?>(
  (ref) => ref.watch(repositoryProvider).watchBoard(),
);

final connectionProvider = StreamProvider<bool>(
  (ref) => ref.watch(repositoryProvider).watchConnection(),
);

final userProvider = StreamProvider<String?>(
  (ref) => ref.watch(repositoryProvider).watchUser(),
);

final officialProvider = StreamProvider.autoDispose<bool>((ref) {
  final uid = ref.watch(userProvider).asData?.value;
  return uid == null
      ? Stream.value(false)
      : ref.watch(repositoryProvider).watchOfficial(uid);
});

final matchUpdateProvider = NotifierProvider<MatchUpdate, bool>(
  MatchUpdate.new,
);

class MatchUpdate extends Notifier<bool> {
  @override
  bool build() => false;

  Future<BoardResult> submit(MatchAction action, int revision) async {
    if (state) return const Rejected(BoardIssue.conflict);
    state = true;
    try {
      return await ref.read(repositoryProvider).apply(action, revision);
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
