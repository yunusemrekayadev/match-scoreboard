import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/scoreboard.dart';
import 'board_labels.dart';
import 'scoreboard_providers.dart';

class RefereePanel extends ConsumerWidget {
  const RefereePanel({required this.board, super.key});

  final MatchBoard? board;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context)!;
    final user = ref.watch(userProvider);
    return user.when(
      loading: () => const LinearProgressIndicator(),
      error: (error, _) => Text(issueLabel(text, issueOf(error))),
      data: (uid) {
        if (uid == null) return const _RefereeSession();
        final access = ref.watch(officialProvider);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            access.when(
              skipLoadingOnReload: false,
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Text(issueLabel(text, issueOf(error))),
              data: (allowed) {
                if (!allowed) return Text(text.noAssignment);
                final current = board;
                return current == null
                    ? Text(text.missingMatch)
                    : _ScoreControls(board: current);
              },
            ),
            const SizedBox(height: 12),
            const _RefereeSession(signedIn: true),
          ],
        );
      },
    );
  }
}

class _RefereeSession extends ConsumerStatefulWidget {
  const _RefereeSession({this.signedIn = false});

  final bool signedIn;

  @override
  ConsumerState<_RefereeSession> createState() => _RefereeSessionState();
}

class _RefereeSessionState extends ConsumerState<_RefereeSession> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  BoardIssue? _issue;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !(_form.currentState?.validate() ?? true)) return;
    final repository = ref.read(repositoryProvider);
    setState(() {
      _busy = true;
      _issue = null;
    });
    final result = widget.signedIn
        ? await repository.signOut()
        : await repository.signIn(_email.text.trim(), _password.text);
    if (!mounted) return;
    if (result is Applied) _password.clear();
    setState(() {
      _busy = false;
      if (result case Rejected(:final issue)) _issue = issue;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final demo = ref.watch(repositoryProvider).isDemo;
    final error = _issue;
    if (widget.signedIn) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: _busy ? null : _submit,
            icon: const Icon(Icons.logout),
            label: Text(text.signOut),
          ),
          if (error != null) _Feedback(message: issueLabel(text, error)),
        ],
      );
    }
    return Form(
      key: _form,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!demo) ...[
              Text(text.refereeIntro),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('referee-email'),
                controller: _email,
                enabled: !_busy,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                maxLength: 254,
                decoration: InputDecoration(
                  labelText: text.email,
                  counterText: '',
                ),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
                      ? null
                      : text.invalidEmail;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('referee-password'),
                controller: _password,
                enabled: !_busy,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(labelText: text.password),
                validator: (value) => value == null || value.isEmpty
                    ? text.passwordRequired
                    : null,
              ),
              const SizedBox(height: 12),
            ],
            if (_busy) const LinearProgressIndicator(),
            if (error != null) _Feedback(message: issueLabel(text, error)),
            FilledButton.icon(
              onPressed: _busy ? null : _submit,
              icon: const Icon(Icons.sports),
              label: Text(demo ? text.openDesk : text.signIn),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreControls extends ConsumerWidget {
  const _ScoreControls({required this.board});

  final MatchBoard board;

  Future<void> _submit(
    BuildContext context,
    WidgetRef ref,
    MatchAction action,
  ) async {
    final text = AppLocalizations.of(context)!;
    if (action is MoveToNextPhase &&
        board.state.phase == MatchPhase.secondHalf) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(text.confirmFinish),
          content: Text(text.finishDetail),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(text.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(text.finalWhistle),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
    }
    final result = await ref
        .read(matchUpdateProvider.notifier)
        .submit(action, board.state.revision);
    if (!context.mounted) return;
    if (result case Rejected(:final issue)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(issueLabel(AppLocalizations.of(context)!, issue)),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context)!;
    final theme = Theme.of(context).textTheme;
    final connected = ref.watch(connectionProvider).asData?.value ?? false;
    final updating = ref.watch(matchUpdateProvider);
    final phase = board.state.phase;
    final canEdit = connected && !updating && phase.allowsGoals;
    final canAdvance = connected && !updating && phase.next != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!connected) _Feedback(message: text.offlineDesk),
        if (updating) ...[
          const LinearProgressIndicator(),
          _Feedback(message: text.sendPending),
        ],
        Text(
          text.scoreControls,
          style: theme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (!phase.allowsGoals)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              phase == MatchPhase.finished
                  ? text.finishDetail
                  : text.lockedScore,
            ),
          ),
        for (final side in Side.values)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(board.name(side), style: theme.titleMedium),
                Wrap(
                  spacing: 8,
                  children: [
                    Tooltip(
                      message: text.addFor(board.name(side)),
                      excludeFromSemantics: true,
                      child: Semantics(
                        label: text.addFor(board.name(side)),
                        child: FilledButton.tonalIcon(
                          key: ValueKey('add-${side.name}'),
                          icon: const Icon(Icons.add),
                          label: Text(text.addGoal),
                          onPressed: canEdit && board.state.score(side) < 99
                              ? () => _submit(context, ref, ChangeGoal(side))
                              : null,
                        ),
                      ),
                    ),
                    Tooltip(
                      message: text.removeFor(board.name(side)),
                      excludeFromSemantics: true,
                      child: Semantics(
                        label: text.removeFor(board.name(side)),
                        child: OutlinedButton.icon(
                          key: ValueKey('correct-${side.name}'),
                          icon: const Icon(Icons.remove),
                          label: Text(text.removeGoal),
                          onPressed: canEdit && board.state.score(side) > 0
                              ? () => _submit(
                                  context,
                                  ref,
                                  ChangeGoal(side, correction: true),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        if (phase.next != null) ...[
          const SizedBox(height: 18),
          Text(text.phaseControl, style: theme.titleMedium),
          const SizedBox(height: 4),
          OutlinedButton.icon(
            key: const Key('advance-phase'),
            onPressed: canAdvance
                ? () => _submit(context, ref, const MoveToNextPhase())
                : null,
            icon: const Icon(Icons.timer_outlined),
            label: Text(actionLabel(text, phase)),
          ),
        ],
      ],
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(message),
    ),
  );
}
