import '../../../l10n/app_localizations.dart';
import '../domain/scoreboard.dart';

String phaseLabel(AppLocalizations text, MatchPhase phase) => switch (phase) {
  MatchPhase.scheduled => text.scheduled,
  MatchPhase.firstHalf => text.firstHalf,
  MatchPhase.halfTime => text.halfTime,
  MatchPhase.secondHalf => text.secondHalf,
  MatchPhase.finished => text.finished,
};

String actionLabel(AppLocalizations text, MatchPhase phase) => switch (phase) {
  MatchPhase.scheduled => text.kickoff,
  MatchPhase.firstHalf => text.interval,
  MatchPhase.halfTime => text.resume,
  MatchPhase.secondHalf => text.finalWhistle,
  MatchPhase.finished => text.finished,
};

String issueLabel(AppLocalizations text, BoardIssue issue) => switch (issue) {
  BoardIssue.offline => text.errOffline,
  BoardIssue.conflict => text.errConflict,
  BoardIssue.forbidden => text.errForbidden,
  BoardIssue.invalid => text.errInvalid,
  BoardIssue.unavailable => text.errUnavailable,
  BoardIssue.credentials => text.errCredentials,
};

BoardIssue issueOf(Object error) =>
    error is BoardException ? error.issue : BoardIssue.unavailable;
