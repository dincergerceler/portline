import 'package:flutter/material.dart';

/// Intentional Swiss / Braun industrial palette.
/// Warm paper light mode, true graphite dark mode, single vermilion accent.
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
    canvas: Color(0xFFF5F4F0),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFECEAE3),
    border: Color(0xFFE2DFD7),
    ink: Color(0xFF171614),
    inkSecondary: Color(0xFF6B6963),
    inkTertiary: Color(0xFF9A978F),
    accent: Color(0xFFD94E28),
    accentSoft: Color(0xFFFBECE7),
    statusOnline: Color(0xFF1F7A4D),
    statusOffline: Color(0xFFB84A39),
  );

  static const dark = PortlineColors(
    canvas: Color(0xFF141413),
    surface: Color(0xFF1E1D1B),
    surfaceAlt: Color(0xFF282724),
    border: Color(0xFF2E2D29),
    ink: Color(0xFFF2F0EA),
    inkSecondary: Color(0xFFA09D95),
    inkTertiary: Color(0xFF706D66),
    accent: Color(0xFFE85D35),
    accentSoft: Color(0xFF331F19),
    statusOnline: Color(0xFF34A86E),
    statusOffline: Color(0xFFD96452),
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
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.ink,
        contentTextStyle: TextStyle(color: c.surface, fontSize: 13),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => Colors.white,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? c.accent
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
