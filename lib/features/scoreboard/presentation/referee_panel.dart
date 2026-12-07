import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/scoreboard.dart';
import 'board_labels.dart';
import 'scoreboard_providers.dart';
import 'scoreboard_widgets.dart';

class RefereePanel extends ConsumerWidget {
  const RefereePanel({required this.board, super.key});

  final MatchBoard? board;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context)!;
    final user = ref.watch(userProvider);
    return user.when(
      loading: () => const LinearProgressIndicator(),
      error: (error, _) => _Feedback(message: issueLabel(text, issueOf(error))),
      data: (uid) {
        if (uid == null) return const _RefereeSession();
        final access = ref.watch(officialProvider);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            access.when(
              skipLoadingOnReload: false,
              loading: () => const LinearProgressIndicator(),
              error: (error, _) =>
                  _Feedback(message: issueLabel(text, issueOf(error))),
              data: (allowed) {
                if (!allowed) return _Feedback(message: text.noAssignment);
                final current = board;
                return current == null
                    ? _Feedback(message: text.missingMatch)
                    : _ScoreControls(board: current);
              },
            ),
            const SizedBox(height: 16),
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
      return SectionCard(
        icon: Icons.verified_user_outlined,
        title: text.refereeSession,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (error != null) _Feedback(message: issueLabel(text, error)),
            OutlinedButton.icon(
              onPressed: _busy ? null : _submit,
              icon: const Icon(Icons.logout),
              label: Text(text.signOut),
            ),
          ],
        ),
      );
    }
    return SectionCard(
      icon: Icons.sports,
      title: text.refereeSession,
      subtitle: demo ? text.refereeCardHint : text.refereeIntro,
      child: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!demo) ...[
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
                    prefixIcon: const Icon(Icons.alternate_email),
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
                  decoration: InputDecoration(
                    labelText: text.password,
                    prefixIcon: const Icon(Icons.lock_outline),
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? text.passwordRequired
                      : null,
                ),
                const SizedBox(height: 12),
              ],
              if (_busy) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 8),
              ],
              if (error != null) _Feedback(message: issueLabel(text, error)),
              FilledButton.icon(
                onPressed: _busy ? null : _submit,
                icon: const Icon(Icons.sports),
                label: Text(demo ? text.openDesk : text.signIn),
              ),
            ],
          ),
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
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context).textTheme;
    final palette = context.palette;
    final connected = ref.watch(connectionProvider).asData?.value ?? false;
    final updating = ref.watch(matchUpdateProvider);
    final phase = board.state.phase;
    final canEdit = connected && !updating && phase.allowsGoals;
    final canAdvance = connected && !updating && phase.next != null;
    final step = phase.index + 1;
    final total = MatchPhase.values.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!connected) _Feedback(message: text.offlineDesk),
        if (updating) ...[
          const LinearProgressIndicator(),
          _Feedback(message: text.sendPending),
        ],
        SectionCard(
          icon: Icons.sports_soccer,
          title: text.scoreControls,
          subtitle: phase.allowsGoals
              ? null
              : phase == MatchPhase.finished
              ? text.finishDetail
              : text.lockedScore,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, side) in Side.values.indexed) ...[
                if (index > 0) const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            TeamCrest(
                              team: board.name(side),
                              color: side == Side.home
                                  ? colors.primary
                                  : palette.scheduled.accent,
                              size: 36,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                board.name(side),
                                style: theme.titleMedium,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              side == Side.home ? text.home : text.away,
                              style: theme.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Tooltip(
                                message: text.addFor(board.name(side)),
                                excludeFromSemantics: true,
                                child: Semantics(
                                  label: text.addFor(board.name(side)),
                                  child: FilledButton.icon(
                                    key: ValueKey('add-${side.name}'),
                                    icon: const Icon(Icons.add),
                                    label: Text(text.addGoal),
                                    onPressed:
                                        canEdit && board.state.score(side) < 99
                                        ? () => _submit(
                                            context,
                                            ref,
                                            ChangeGoal(side),
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Tooltip(
                                message: text.removeFor(board.name(side)),
                                excludeFromSemantics: true,
                                child: Semantics(
                                  label: text.removeFor(board.name(side)),
                                  child: OutlinedButton.icon(
                                    key: ValueKey('correct-${side.name}'),
                                    icon: const Icon(Icons.remove),
                                    label: Text(text.removeGoal),
                                    onPressed:
                                        canEdit && board.state.score(side) > 0
                                        ? () => _submit(
                                            context,
                                            ref,
                                            ChangeGoal(side, correction: true),
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          icon: Icons.timer_outlined,
          title: text.phaseControl,
          subtitle: text.phaseProgress(step, total),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExcludeSemantics(
                child: Row(
                  children: [
                    for (var i = 0; i < total; i++) ...[
                      if (i > 0) const SizedBox(width: 6),
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          height: 8,
                          decoration: BoxDecoration(
                            color: i < step
                                ? colors.primary
                                : colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (phase.next != null) ...[
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  key: const Key('advance-phase'),
                  onPressed: canAdvance
                      ? () => _submit(context, ref, const MoveToNextPhase())
                      : null,
                  icon: Icon(
                    phase == MatchPhase.secondHalf
                        ? Icons.flag_outlined
                        : Icons.play_arrow_rounded,
                  ),
                  label: Text(actionLabel(text, phase)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => FeedbackBanner(message: message);
}
