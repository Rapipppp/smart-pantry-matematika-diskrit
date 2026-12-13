import 'package:flutter/material.dart';

/// Semantic theme extension for Smart Pantry & Discrete Math status tokens.
/// Ensures >= 4.5:1 contrast in both Light and Dark modes without hardcoded hex in widgets.
@immutable
class SmartPantryColors extends ThemeExtension<SmartPantryColors> {
  const SmartPantryColors({
    required this.readyBg,
    required this.readyBorder,
    required this.readyFg,
    required this.partialBg,
    required this.partialBorder,
    required this.partialFg,
    required this.disjointBg,
    required this.disjointBorder,
    required this.disjointFg,
    required this.mathBg,
    required this.mathBorder,
    required this.mathFg,
    required this.mathCodeBg,
    required this.culinaryAccent,
    required this.culinaryAccentBg,
    required this.sidebarBg,
    required this.cardBorder,
    required this.subtleSurface,
    required this.mutedText,
  });

  final Color readyBg;
  final Color readyBorder;
  final Color readyFg;

  final Color partialBg;
  final Color partialBorder;
  final Color partialFg;

  final Color disjointBg;
  final Color disjointBorder;
  final Color disjointFg;

  final Color mathBg;
  final Color mathBorder;
  final Color mathFg;
  final Color mathCodeBg;

  final Color culinaryAccent;
  final Color culinaryAccentBg;

  final Color sidebarBg;
  final Color cardBorder;
  final Color subtleSurface;
  final Color mutedText;

  static const light = SmartPantryColors(
    // Hijau = Siap Masak (R ⊆_m S)
    readyBg: Color(0xFFECFDF5),
    readyBorder: Color(0xFF6EE7B7),
    readyFg: Color(0xFF065F46),
    // Kuning/Amber = Kurang Sebagian (R ∩ S ≠ ∅, R ⊈_m S)
    partialBg: Color(0xFFFFFBEB),
    partialBorder: Color(0xFFFCD34D),
    partialFg: Color(0xFF92400E),
    // Merah = Saling Lepas / Kosong (R ∩ S = ∅ atau S = ∅)
    disjointBg: Color(0xFFFEF2F2),
    disjointBorder: Color(0xFFFCA5A5),
    disjointFg: Color(0xFF991B1B),
    // Academic Math Inspector tokens
    mathBg: Color(0xFFEEF2FF),
    mathBorder: Color(0xFFC7D2FE),
    mathFg: Color(0xFF312E81),
    mathCodeBg: Color(0xFFE0E7FF),
    // Culinary warm terracotta accent
    culinaryAccent: Color(0xFF9A3412),
    culinaryAccentBg: Color(0xFFFFEDD5),
    // Structural surfaces
    sidebarBg: Color(0xFFF3EFE8),
    cardBorder: Color(0xFFE5DEC9),
    subtleSurface: Color(0xFFF7F4EE),
    mutedText: Color(0xFF57534E),
  );

  static const dark = SmartPantryColors(
    readyBg: Color(0xFF063225),
    readyBorder: Color(0xFF059669),
    readyFg: Color(0xFF6EE7B7),
    partialBg: Color(0xFF362207),
    partialBorder: Color(0xFFD97706),
    partialFg: Color(0xFFFDE68A),
    disjointBg: Color(0xFF3B1214),
    disjointBorder: Color(0xFFDC2626),
    disjointFg: Color(0xFFFECACA),
    mathBg: Color(0xFF1A1D36),
    mathBorder: Color(0xFF4338CA),
    mathFg: Color(0xFFC7D2FE),
    mathCodeBg: Color(0xFF121428),
    culinaryAccent: Color(0xFFFB923C),
    culinaryAccentBg: Color(0xFF381D0A),
    sidebarBg: Color(0xFF141B22),
    cardBorder: Color(0xFF2A3642),
    subtleSurface: Color(0xFF182028),
    mutedText: Color(0xFF94A3B8),
  );

  @override
  SmartPantryColors copyWith({
    Color? readyBg,
    Color? readyBorder,
    Color? readyFg,
    Color? partialBg,
    Color? partialBorder,
    Color? partialFg,
    Color? disjointBg,
    Color? disjointBorder,
    Color? disjointFg,
    Color? mathBg,
    Color? mathBorder,
    Color? mathFg,
    Color? mathCodeBg,
    Color? culinaryAccent,
    Color? culinaryAccentBg,
    Color? sidebarBg,
    Color? cardBorder,
    Color? subtleSurface,
    Color? mutedText,
  }) {
    return SmartPantryColors(
      readyBg: readyBg ?? this.readyBg,
      readyBorder: readyBorder ?? this.readyBorder,
      readyFg: readyFg ?? this.readyFg,
      partialBg: partialBg ?? this.partialBg,
      partialBorder: partialBorder ?? this.partialBorder,
      partialFg: partialFg ?? this.partialFg,
      disjointBg: disjointBg ?? this.disjointBg,
      disjointBorder: disjointBorder ?? this.disjointBorder,
      disjointFg: disjointFg ?? this.disjointFg,
      mathBg: mathBg ?? this.mathBg,
      mathBorder: mathBorder ?? this.mathBorder,
      mathFg: mathFg ?? this.mathFg,
      mathCodeBg: mathCodeBg ?? this.mathCodeBg,
      culinaryAccent: culinaryAccent ?? this.culinaryAccent,
      culinaryAccentBg: culinaryAccentBg ?? this.culinaryAccentBg,
      sidebarBg: sidebarBg ?? this.sidebarBg,
      cardBorder: cardBorder ?? this.cardBorder,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      mutedText: mutedText ?? this.mutedText,
    );
  }

  @override
  SmartPantryColors lerp(ThemeExtension<SmartPantryColors>? other, double t) {
    if (other is! SmartPantryColors) return this;
    return SmartPantryColors(
      readyBg: Color.lerp(readyBg, other.readyBg, t)!,
      readyBorder: Color.lerp(readyBorder, other.readyBorder, t)!,
      readyFg: Color.lerp(readyFg, other.readyFg, t)!,
      partialBg: Color.lerp(partialBg, other.partialBg, t)!,
      partialBorder: Color.lerp(partialBorder, other.partialBorder, t)!,
      partialFg: Color.lerp(partialFg, other.partialFg, t)!,
      disjointBg: Color.lerp(disjointBg, other.disjointBg, t)!,
      disjointBorder: Color.lerp(disjointBorder, other.disjointBorder, t)!,
      disjointFg: Color.lerp(disjointFg, other.disjointFg, t)!,
      mathBg: Color.lerp(mathBg, other.mathBg, t)!,
      mathBorder: Color.lerp(mathBorder, other.mathBorder, t)!,
      mathFg: Color.lerp(mathFg, other.mathFg, t)!,
      mathCodeBg: Color.lerp(mathCodeBg, other.mathCodeBg, t)!,
      culinaryAccent: Color.lerp(culinaryAccent, other.culinaryAccent, t)!,
      culinaryAccentBg: Color.lerp(culinaryAccentBg, other.culinaryAccentBg, t)!,
      sidebarBg: Color.lerp(sidebarBg, other.sidebarBg, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
    );
  }
}

extension SmartPantryThemeContext on BuildContext {
  SmartPantryColors get spColors =>
      Theme.of(this).extension<SmartPantryColors>() ?? SmartPantryColors.light;

  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
}

class AppTheme {
  AppTheme._();

  static const List<String> mathFontFallback = [
    'Cascadia Mono',
    'Consolas',
    'JetBrains Mono',
    'SF Mono',
    'monospace',
  ];

  static TextStyle mathStyle(BuildContext context, {double fontSize = 13, FontWeight fontWeight = FontWeight.w500, Color? color}) {
    final sp = context.spColors;
    return TextStyle(
      fontFamily: 'Consolas',
      fontFamilyFallback: mathFontFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 1.5,
      color: color ?? sp.mathFg,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle tabularStyle(TextStyle? base) {
    return (base ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData light() {
    const primary = Color(0xFF047857); // Deep botanical emerald (>=5.4:1 on white)
    const secondary = Color(0xFF9A3412); // Culinary terracotta (>=5.8:1 on white)
    const surface = Color(0xFFFFFFFF);
    const background = Color(0xFFFAF7F2); // Warm alabaster canvas
    const onSurface = Color(0xFF1C1917); // Deep warm charcoal

    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
      primary: primary,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFD1FAE5),
      onPrimaryContainer: const Color(0xFF064E3B),
      secondary: secondary,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFFFEDD5),
      onSecondaryContainer: const Color(0xFF7C2D12),
      tertiary: const Color(0xFF3730A3),
      onTertiary: Colors.white,
      tertiaryContainer: const Color(0xFFE0E7FF),
      onTertiaryContainer: const Color(0xFF1E1B4B),
      surface: surface,
      onSurface: onSurface,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFF7F4EE),
      surfaceContainer: const Color(0xFFF3EFE8),
      surfaceContainerHigh: const Color(0xFFECE6DC),
      outline: const Color(0xFFD6CFC2),
      outlineVariant: const Color(0xFFE5DEC9),
      error: const Color(0xFFB91C1C),
      onError: Colors.white,
    );

    return _buildTheme(
      scheme: scheme,
      scaffoldBg: background,
      spColors: SmartPantryColors.light,
    );
  }

  static ThemeData dark() {
    const primary = Color(0xFF34D399);
    const secondary = Color(0xFFFB923C);
    const surface = Color(0xFF1C252E);
    const background = Color(0xFF0F1419);
    const onSurface = Color(0xFFF1F5F9);

    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
      primary: primary,
      onPrimary: const Color(0xFF022C22),
      primaryContainer: const Color(0xFF064E3B),
      onPrimaryContainer: const Color(0xFFA7F3D0),
      secondary: secondary,
      onSecondary: const Color(0xFF2A1205),
      secondaryContainer: const Color(0xFF431407),
      onSecondaryContainer: const Color(0xFFFED7AA),
      tertiary: const Color(0xFF818CF8),
      onTertiary: const Color(0xFF1E1B4B),
      tertiaryContainer: const Color(0xFF312E81),
      onTertiaryContainer: const Color(0xFFE0E7FF),
      surface: surface,
      onSurface: onSurface,
      surfaceContainerLowest: const Color(0xFF12181F),
      surfaceContainerLow: const Color(0xFF161E26),
      surfaceContainer: const Color(0xFF1C252E),
      surfaceContainerHigh: const Color(0xFF24303C),
      outline: const Color(0xFF3E4C59),
      outlineVariant: const Color(0xFF2A3642),
      error: const Color(0xFFF87171),
      onError: const Color(0xFF450A0A),
    );

    return _buildTheme(
      scheme: scheme,
      scaffoldBg: background,
      spColors: SmartPantryColors.dark,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required Color scaffoldBg,
    required SmartPantryColors spColors,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      extensions: [spColors],
    );

    final textTheme = base.textTheme.copyWith(
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: scheme.onSurface,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: scheme.onSurface,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: scheme.onSurface,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      titleSmall: base.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(
        fontSize: 16,
        height: 1.5,
        color: scheme.onSurface,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.5,
        color: scheme.onSurface,
      ),
      bodySmall: base.textTheme.bodySmall?.copyWith(
        fontSize: 12.5,
        height: 1.45,
        color: spColors.mutedText,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: spColors.cardBorder, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: spColors.cardBorder,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: spColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 46),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: BorderSide(color: scheme.outline),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(color: spColors.cardBorder),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
