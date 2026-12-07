import 'package:flutter/material.dart';

/// Brand colors shared by the light and dark themes.
abstract final class PitchBrand {
  static const seed = Color(0xff059669);
  static const emerald = Color(0xff059669);
  static const pitch = Color(0xff065f46);
  static const night = Color(0xff022c22);
  static const volt = Color(0xffd9f99d);
  static const onVolt = Color(0xff1a2e05);

  /// The floodlit-pitch gradient used by the logo mark and the scoreboard.
  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xff047857), Color(0xff064e3b), night],
    stops: [0, 0.55, 1],
  );
}

/// One semantic color pair: a strong accent and a soft container.
@immutable
class Tone {
  const Tone(this.accent, this.container, this.onContainer);

  final Color accent;
  final Color container;
  final Color onContainer;

  static Tone lerp(Tone a, Tone b, double t) => Tone(
    Color.lerp(a.accent, b.accent, t)!,
    Color.lerp(a.container, b.container, t)!,
    Color.lerp(a.onContainer, b.onContainer, t)!,
  );
}

/// Scoreboard colors that Material's [ColorScheme] does not cover.
@immutable
class ScoreboardPalette extends ThemeExtension<ScoreboardPalette> {
  const ScoreboardPalette({
    required this.live,
    required this.paused,
    required this.scheduled,
    required this.finished,
    required this.warning,
    required this.boardGradient,
    required this.onBoard,
    required this.onBoardMuted,
    required this.boardLine,
    required this.homeCrest,
    required this.awayCrest,
  });

  final Tone live;
  final Tone paused;
  final Tone scheduled;
  final Tone finished;
  final Tone warning;
  final Gradient boardGradient;
  final Color onBoard;
  final Color onBoardMuted;
  final Color boardLine;
  final Color homeCrest;
  final Color awayCrest;

  static const light = ScoreboardPalette(
    live: Tone(Color(0xffdc2626), Color(0xfffee2e2), Color(0xff7f1d1d)),
    paused: Tone(Color(0xffd97706), Color(0xfffef3c7), Color(0xff78350f)),
    scheduled: Tone(Color(0xff0284c7), Color(0xffe0f2fe), Color(0xff0c4a6e)),
    finished: Tone(Color(0xff475569), Color(0xffe2e8f0), Color(0xff1e293b)),
    warning: Tone(Color(0xffb45309), Color(0xfffff7ed), Color(0xff7c2d12)),
    boardGradient: PitchBrand.gradient,
    onBoard: Color(0xfff7fee7),
    onBoardMuted: Color(0xffa7d9c2),
    boardLine: Color(0x33ffffff),
    homeCrest: Color(0xffd9f99d),
    awayCrest: Color(0xffbae6fd),
  );

  static const dark = ScoreboardPalette(
    live: Tone(Color(0xfff87171), Color(0xff3f1416), Color(0xfffecaca)),
    paused: Tone(Color(0xfffbbf24), Color(0xff3b2a0a), Color(0xfffde68a)),
    scheduled: Tone(Color(0xff38bdf8), Color(0xff0c2d44), Color(0xffbae6fd)),
    finished: Tone(Color(0xff94a3b8), Color(0xff1e293b), Color(0xffe2e8f0)),
    warning: Tone(Color(0xfffb923c), Color(0xff36200f), Color(0xfffed7aa)),
    boardGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xff065f46), Color(0xff053b2e), Color(0xff011a14)],
      stops: [0, 0.55, 1],
    ),
    onBoard: Color(0xfff7fee7),
    onBoardMuted: Color(0xff9ccfb8),
    boardLine: Color(0x29ffffff),
    homeCrest: Color(0xffd9f99d),
    awayCrest: Color(0xffbae6fd),
  );

  @override
  ScoreboardPalette copyWith() => this;

  @override
  ScoreboardPalette lerp(ScoreboardPalette? other, double t) {
    if (other == null) return this;
    return ScoreboardPalette(
      live: Tone.lerp(live, other.live, t),
      paused: Tone.lerp(paused, other.paused, t),
      scheduled: Tone.lerp(scheduled, other.scheduled, t),
      finished: Tone.lerp(finished, other.finished, t),
      warning: Tone.lerp(warning, other.warning, t),
      boardGradient: Gradient.lerp(boardGradient, other.boardGradient, t)!,
      onBoard: Color.lerp(onBoard, other.onBoard, t)!,
      onBoardMuted: Color.lerp(onBoardMuted, other.onBoardMuted, t)!,
      boardLine: Color.lerp(boardLine, other.boardLine, t)!,
      homeCrest: Color.lerp(homeCrest, other.homeCrest, t)!,
      awayCrest: Color.lerp(awayCrest, other.awayCrest, t)!,
    );
  }
}

extension ScoreboardThemeX on BuildContext {
  ScoreboardPalette get palette =>
      Theme.of(this).extension<ScoreboardPalette>() ?? ScoreboardPalette.light;
}

ThemeData scoreboardTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = ColorScheme.fromSeed(
    seedColor: PitchBrand.seed,
    brightness: brightness,
  );
  final colors = base.copyWith(
    primary: dark ? const Color(0xff34d399) : const Color(0xff047857),
    onPrimary: dark ? const Color(0xff022c22) : Colors.white,
    primaryContainer: dark ? const Color(0xff064e3b) : const Color(0xffd1fae5),
    onPrimaryContainer: dark
        ? const Color(0xffa7f3d0)
        : const Color(0xff064e3b),
    secondaryContainer: dark
        ? const Color(0xff1f3a12)
        : const Color(0xffecfccb),
    onSecondaryContainer: dark
        ? const Color(0xffd9f99d)
        : const Color(0xff365314),
    surface: dark ? const Color(0xff0b1411) : const Color(0xfff6f8f5),
    onSurface: dark ? const Color(0xffe3ede8) : const Color(0xff0f1f19),
    onSurfaceVariant: dark ? const Color(0xff9fb5ab) : const Color(0xff52645c),
    surfaceContainerLowest: dark ? const Color(0xff07100d) : Colors.white,
    surfaceContainerLow: dark ? const Color(0xff111c18) : Colors.white,
    surfaceContainer: dark ? const Color(0xff15221d) : const Color(0xffeef3ef),
    surfaceContainerHigh: dark
        ? const Color(0xff1b2a24)
        : const Color(0xffe6ede8),
    surfaceContainerHighest: dark
        ? const Color(0xff22332c)
        : const Color(0xffdde6e0),
    outline: dark ? const Color(0xff4c6158) : const Color(0xff9fb1a8),
    outlineVariant: dark ? const Color(0xff26362f) : const Color(0xffdbe4de),
  );
  final text = ThemeData(useMaterial3: true, colorScheme: colors).textTheme;
  final textTheme = text
      .copyWith(
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        titleLarge: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      )
      .apply(bodyColor: colors.onSurface, displayColor: colors.onSurface);
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );
  const buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 14);
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colors,
    textTheme: textTheme,
    scaffoldBackgroundColor: colors.surface,
    extensions: [dark ? ScoreboardPalette.dark : ScoreboardPalette.light],
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      foregroundColor: colors.onSurface,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontSize: 22,
        letterSpacing: -0.6,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: buttonPadding,
        minimumSize: const Size(64, 50),
        shape: rounded,
        textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: buttonPadding,
        minimumSize: const Size(64, 50),
        shape: rounded,
        side: BorderSide(color: colors.outline),
        textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: rounded,
        textStyle: textTheme.labelLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLowest,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: MenuStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.primary,
      linearTrackColor: colors.primaryContainer,
      borderRadius: BorderRadius.circular(8),
    ),
    dividerTheme: DividerThemeData(color: colors.outlineVariant, space: 1),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: colors.inverseSurface,
        borderRadius: BorderRadius.circular(10),
      ),
    ),
  );
}
