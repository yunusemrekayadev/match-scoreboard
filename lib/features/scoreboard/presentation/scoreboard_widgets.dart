import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/scoreboard.dart';
import 'board_labels.dart';

/// The color pair that represents a match phase.
Tone phaseTone(BuildContext context, MatchPhase phase) {
  final palette = context.palette;
  return switch (phase) {
    MatchPhase.scheduled => palette.scheduled,
    MatchPhase.firstHalf || MatchPhase.secondHalf => palette.live,
    MatchPhase.halfTime => palette.paused,
    MatchPhase.finished => palette.finished,
  };
}

IconData phaseIcon(MatchPhase phase) => switch (phase) {
  MatchPhase.scheduled => Icons.event_outlined,
  MatchPhase.firstHalf || MatchPhase.secondHalf => Icons.sports_soccer,
  MatchPhase.halfTime => Icons.pause_circle_outline,
  MatchPhase.finished => Icons.flag_outlined,
};

/// The rounded gradient badge used as the app's logo.
class LogoMark extends StatelessWidget {
  const LogoMark({this.size = 34, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: PitchBrand.gradient,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        Icons.scoreboard_outlined,
        size: size * 0.56,
        color: PitchBrand.volt,
      ),
    ),
  );
}

/// A circular badge with a team's initials.
class TeamCrest extends StatelessWidget {
  const TeamCrest({
    required this.team,
    required this.color,
    this.size = 56,
    super.key,
  });

  final String team;
  final Color color;
  final double size;

  static String initials(String team) {
    final words = team
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) return words.first.characters.first.toUpperCase();
    return words
        .take(2)
        .map((word) => word.characters.first.toUpperCase())
        .join();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.16),
        border: Border.all(color: color.withValues(alpha: 0.7), width: 2),
      ),
      child: Text(
        initials(team),
        style: TextStyle(
          color: color,
          fontSize: size * 0.34,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
    ),
  );
}

/// A pill that names the current match phase.
class PhaseChip extends StatelessWidget {
  const PhaseChip({required this.phase, this.onBoard = false, super.key});

  final MatchPhase phase;
  final bool onBoard;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final tone = phaseTone(context, phase);
    final background = onBoard ? PitchBrand.volt : tone.container;
    final foreground = onBoard ? PitchBrand.onVolt : tone.onContainer;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: background,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 7, 14, 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(phaseIcon(phase), size: 16, color: foreground),
            const SizedBox(width: 6),
            Text(
              phaseLabel(text, phase),
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: foreground, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

/// A red "live" badge shown while either half is in play.
class LiveBadge extends StatelessWidget {
  const LiveBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: const ShapeDecoration(
        color: Color(0xffdc2626),
        shape: StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              text.live,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A soft pill with an icon and a short status message.
class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.icon,
    required this.label,
    required this.tone,
    super.key,
  });

  final IconData icon;
  final String label;
  final Tone tone;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: tone.container,
      shape: const StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: tone.accent),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: tone.onContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A card with an icon header, used to group the referee and settings tools.
class SectionCard extends StatelessWidget {
  const SectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: colors.onPrimaryContainer, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.titleMedium),
                      if (subtitle case final subtitle?)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            subtitle,
                            style: theme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

/// An inline message that screen readers announce when it appears.
class FeedbackBanner extends StatelessWidget {
  const FeedbackBanner({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final tone = context.palette.warning;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tone.container,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: tone.accent.withValues(alpha: 0.35)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 20, color: tone.accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: tone.onContainer),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
