import 'package:flutter/material.dart';

/// Authentic native Apple iOS HIG system palette.
/// Cool iOS grouped gray (#F2F2F7) in Light mode, true OLED Black (#000000)
/// in Dark mode, and Apple System Blue (#007AFF / #0A84FF) accent.
class PortlineColors extends ThemeExtension<PortlineColors> {
  const PortlineColors({
    required this.canvas,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.ink,
    required this.inkSecondary,
    required this.inkTertiary,
    required this.accent,
    required this.accentSoft,
    required this.statusOnline,
    required this.statusOffline,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color ink;
  final Color inkSecondary;
  final Color inkTertiary;
  final Color accent;
  final Color accentSoft;
  final Color statusOnline;
  final Color statusOffline;

  static const light = PortlineColors(
    canvas: Color(0xFFF2F2F7),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFE5E5EA),
    border: Color(0xFFE2E2E7),
    ink: Color(0xFF1C1C1E),
    inkSecondary: Color(0xFF636366),
    inkTertiary: Color(0xFF8E8E93),
    accent: Color(0xFF007AFF),
    accentSoft: Color(0xFFE8F2FF),
    statusOnline: Color(0xFF34C759),
    statusOffline: Color(0xFFFF3B30),
  );

  static const dark = PortlineColors(
    canvas: Color(0xFF000000),
    surface: Color(0xFF1C1C1E),
    surfaceAlt: Color(0xFF2C2C2E),
    border: Color(0xFF38383A),
    ink: Color(0xFFFFFFFF),
    inkSecondary: Color(0xFFAEAEB2),
    inkTertiary: Color(0xFF636366),
    accent: Color(0xFF0A84FF),
    accentSoft: Color(0xFF13263D),
    statusOnline: Color(0xFF30D158),
    statusOffline: Color(0xFFFF453A),
  );

  @override
  PortlineColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceAlt,
    Color? border,
    Color? ink,
    Color? inkSecondary,
    Color? inkTertiary,
    Color? accent,
    Color? accentSoft,
    Color? statusOnline,
    Color? statusOffline,
  }) {
    return PortlineColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      border: border ?? this.border,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkTertiary: inkTertiary ?? this.inkTertiary,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      statusOnline: statusOnline ?? this.statusOnline,
      statusOffline: statusOffline ?? this.statusOffline,
    );
  }

  @override
  PortlineColors lerp(ThemeExtension<PortlineColors>? other, double t) {
    if (other is! PortlineColors) return this;
    return PortlineColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkTertiary: Color.lerp(inkTertiary, other.inkTertiary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      statusOnline: Color.lerp(statusOnline, other.statusOnline, t)!,
      statusOffline: Color.lerp(statusOffline, other.statusOffline, t)!,
    );
  }
}

class PortlineTheme {
  static ThemeData build(Brightness brightness) {
    final c = brightness == Brightness.dark
        ? PortlineColors.dark
        : PortlineColors.light;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: c.canvas,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.accent,
        onPrimary: Colors.white,
        secondary: c.ink,
        onSecondary: c.surface,
        error: c.statusOffline,
        onError: Colors.white,
        surface: c.surface,
        onSurface: c.ink,
        outline: c.border,
      ),
      dividerColor: c.border,
      appBarTheme: AppBarTheme(
        backgroundColor: c.canvas,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: c.ink,
          fontSize: 21,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.45,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.ink,
        contentTextStyle: TextStyle(color: c.surface, fontSize: 13),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => Colors.white,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? c.statusOnline
              : c.border,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      extensions: [c],
    );
  }
}

extension PortlineThemeContext on BuildContext {
  PortlineColors get colors =>
      Theme.of(this).extension<PortlineColors>() ?? PortlineColors.light;
}
