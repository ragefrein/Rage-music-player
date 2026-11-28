import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

@immutable
class RagePalette extends ThemeExtension<RagePalette> {
  const RagePalette({
    required this.canvas,
    required this.surface,
    required this.surfaceElevated,
    required this.ink,
    required this.inkSecondary,
    required this.inkTertiary,
    required this.hairline,
    required this.accent,
    required this.accentSoft,
    required this.chipBackground,
    required this.activePill,
    required this.onActivePill,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceElevated;
  final Color ink;
  final Color inkSecondary;
  final Color inkTertiary;
  final Color hairline;
  final Color accent;
  final Color accentSoft;
  final Color chipBackground;
  final Color activePill;
  final Color onActivePill;

  static const light = RagePalette(
    canvas: Color(0xFFFFFFFF),
    surface: Color(0xFFF6F6F6),
    surfaceElevated: Color(0xFFFAFAFA),
    ink: Color(0xFF0A0A0A),
    inkSecondary: Color(0xFF6B6B6B),
    inkTertiary: Color(0xFF9A9A9A),
    hairline: Color(0xFFEAEAEA),
    accent: Color(0xFFE11D2E),
    accentSoft: Color(0xFFFDECEE),
    chipBackground: Color(0xFFF2F2F2),
    activePill: Color(0xFF0A0A0A),
    onActivePill: Color(0xFFFFFFFF),
  );

  static const dark = RagePalette(
    canvas: Color(0xFF0C0C0C),
    surface: Color(0xFF161616),
    surfaceElevated: Color(0xFF1E1E1E),
    ink: Color(0xFFF5F5F5),
    inkSecondary: Color(0xFFA0A0A0),
    inkTertiary: Color(0xFF6E6E6E),
    hairline: Color(0xFF242424),
    accent: Color(0xFFFF3B4E),
    accentSoft: Color(0xFF2B1316),
    chipBackground: Color(0xFF1C1C1C),
    activePill: Color(0xFFF5F5F5),
    onActivePill: Color(0xFF0C0C0C),
  );

  @override
  RagePalette copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceElevated,
    Color? ink,
    Color? inkSecondary,
    Color? inkTertiary,
    Color? hairline,
    Color? accent,
    Color? accentSoft,
    Color? chipBackground,
    Color? activePill,
    Color? onActivePill,
  }) {
    return RagePalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkTertiary: inkTertiary ?? this.inkTertiary,
      hairline: hairline ?? this.hairline,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      chipBackground: chipBackground ?? this.chipBackground,
      activePill: activePill ?? this.activePill,
      onActivePill: onActivePill ?? this.onActivePill,
    );
  }

  @override
  RagePalette lerp(ThemeExtension<RagePalette>? other, double t) {
    if (other is! RagePalette) return this;
    return RagePalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkTertiary: Color.lerp(inkTertiary, other.inkTertiary, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      chipBackground: Color.lerp(chipBackground, other.chipBackground, t)!,
      activePill: Color.lerp(activePill, other.activePill, t)!,
      onActivePill: Color.lerp(onActivePill, other.onActivePill, t)!,
    );
  }
}

extension RageThemeContext on BuildContext {
  RagePalette get palette =>
      Theme.of(this).extension<RagePalette>() ?? RagePalette.light;
}

class RageTheme {
  static ThemeData light() => _build(Brightness.light, RagePalette.light);
  static ThemeData dark() => _build(Brightness.dark, RagePalette.dark);

  static ThemeData _build(Brightness brightness, RagePalette p) {
    final isLight = brightness == Brightness.light;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: p.ink,
      onPrimary: p.canvas,
      secondary: p.accent,
      onSecondary: Colors.white,
      error: p.accent,
      onError: Colors.white,
      surface: p.canvas,
      onSurface: p.ink,
      surfaceContainerHighest: p.surface,
      onSurfaceVariant: p.inkSecondary,
      outline: p.hairline,
      outlineVariant: p.hairline,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: p.canvas,
      colorScheme: colorScheme,
      extensions: [p],
      splashFactory: InkSparkle.splashFactory,
      dividerColor: p.hairline,
      dividerTheme: DividerThemeData(
        color: p.hairline,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.canvas,
        foregroundColor: p.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
          statusBarBrightness: isLight ? Brightness.light : Brightness.dark,
          systemNavigationBarColor: p.canvas,
          systemNavigationBarIconBrightness:
              isLight ? Brightness.dark : Brightness.light,
        ),
        titleTextStyle: TextStyle(
          color: p.ink,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.65,
          height: 1.15,
          color: p.ink,
        ),
        headlineSmall: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          height: 1.2,
          color: p.ink,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.35,
          color: p.ink,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: p.ink,
        ),
        titleSmall: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
          color: p.ink,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: p.ink,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: p.inkSecondary,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          color: p.inkSecondary,
        ),
        labelSmall: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
          color: p.inkSecondary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.ink,
        contentTextStyle: TextStyle(
          color: p.canvas,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.canvas,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        hintStyle: TextStyle(color: p.inkSecondary, fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.hairline, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.hairline, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.ink, width: 1.2),
        ),
      ),
    );
  }

  static const tabularStyle = TextStyle(
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
