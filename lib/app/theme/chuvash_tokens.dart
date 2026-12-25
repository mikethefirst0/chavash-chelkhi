import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';

/// Chuvash embroidery palette and vowel-harmony colours (blueprint §2).
@immutable
class ChuvashTokens extends ThemeExtension<ChuvashTokens> {
  const ChuvashTokens({
    required this.scarlet,
    required this.ochre,
    required this.linen,
    required this.conifer,
    required this.backRow,
    required this.frontRow,
    required this.backRowContainer,
    required this.frontRowContainer,
  });

  static const scarletSeed = Color(0xFFB71C1C);
  static const ochreSeed = Color(0xFFC68B2C);
  static const linenSeed = Color(0xFFFAF6F0);
  static const coniferSeed = Color(0xFF2E6B5E);

  static const light = ChuvashTokens(
    scarlet: scarletSeed,
    ochre: ochreSeed,
    linen: linenSeed,
    conifer: coniferSeed,
    backRow: ochreSeed,
    frontRow: coniferSeed,
    backRowContainer: Color(0xFFF6E7C8),
    frontRowContainer: Color(0xFFD6EAE4),
  );

  static const dark = ChuvashTokens(
    scarlet: Color(0xFFEF9A9A),
    ochre: Color(0xFFE6B866),
    linen: Color(0xFF2A2622),
    conifer: Color(0xFF7FC4B3),
    backRow: Color(0xFFE6B866),
    frontRow: Color(0xFF7FC4B3),
    backRowContainer: Color(0xFF4A3716),
    frontRowContainer: Color(0xFF1D4037),
  );

  final Color scarlet;
  final Color ochre;
  final Color linen;
  final Color conifer;

  /// Back (hard) vowel row: а, ӑ, о, у, ы.
  final Color backRow;

  /// Front (soft) vowel row: е, ӗ, ӳ, и, э.
  final Color frontRow;

  /// Soft tint background for hard-row vowel badges.
  final Color backRowContainer;

  /// Soft tint background for soft-row vowel badges.
  final Color frontRowContainer;

  /// Semantic alias for back (hard) vowel harmony accent.
  Color get hardVowelAccent => backRow;

  /// Semantic alias for front (soft) vowel harmony accent.
  Color get softVowelAccent => frontRow;

  static ChuvashTokens of(BuildContext context) =>
      Theme.of(context).extension<ChuvashTokens>() ?? light;

  @override
  ChuvashTokens copyWith({
    Color? scarlet,
    Color? ochre,
    Color? linen,
    Color? conifer,
    Color? backRow,
    Color? frontRow,
    Color? backRowContainer,
    Color? frontRowContainer,
  }) => ChuvashTokens(
    scarlet: scarlet ?? this.scarlet,
    ochre: ochre ?? this.ochre,
    linen: linen ?? this.linen,
    conifer: conifer ?? this.conifer,
    backRow: backRow ?? this.backRow,
    frontRow: frontRow ?? this.frontRow,
    backRowContainer: backRowContainer ?? this.backRowContainer,
    frontRowContainer: frontRowContainer ?? this.frontRowContainer,
  );

  @override
  ChuvashTokens lerp(ChuvashTokens? other, double t) {
    if (other == null) return this;
    return ChuvashTokens(
      scarlet: Color.lerp(scarlet, other.scarlet, t)!,
      ochre: Color.lerp(ochre, other.ochre, t)!,
      linen: Color.lerp(linen, other.linen, t)!,
      conifer: Color.lerp(conifer, other.conifer, t)!,
      backRow: Color.lerp(backRow, other.backRow, t)!,
      frontRow: Color.lerp(frontRow, other.frontRow, t)!,
      backRowContainer: Color.lerp(
        backRowContainer,
        other.backRowContainer,
        t,
      )!,
      frontRowContainer: Color.lerp(
        frontRowContainer,
        other.frontRowContainer,
        t,
      )!,
    );
  }
}

/// Builds the Material You theme from the platform dynamic scheme, or the
/// Chuvash embroidery palette fallback when dynamic colour is unavailable.
ThemeData buildChuvashTheme(ColorScheme? dynamicScheme, Brightness brightness) {
  final isLight = brightness == Brightness.light;
  final scheme =
      dynamicScheme?.harmonized() ??
      ColorScheme.fromSeed(
        seedColor: ChuvashTokens.scarletSeed,
        secondary: isLight ? ChuvashTokens.ochreSeed : null,
        tertiary: isLight ? ChuvashTokens.coniferSeed : null,
        surface: isLight ? ChuvashTokens.linenSeed : null,
        brightness: brightness,
      );

  final baseTokens = isLight ? ChuvashTokens.light : ChuvashTokens.dark;
  final tokens = dynamicScheme == null
      ? baseTokens
      : baseTokens.copyWith(
          backRow: baseTokens.backRow.harmonizeWith(scheme.primary),
          frontRow: baseTokens.frontRow.harmonizeWith(scheme.primary),
          backRowContainer: baseTokens.backRowContainer.harmonizeWith(
            scheme.primary,
          ),
          frontRowContainer: baseTokens.frontRowContainer.harmonizeWith(
            scheme.primary,
          ),
        );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    appBarTheme: AppBarThemeData(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: isLight ? scheme.surfaceContainerLow : scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: scheme.secondaryContainer,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
    extensions: [tokens],
  );
}
