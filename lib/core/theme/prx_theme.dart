import 'package:flutter/material.dart';
import 'prx_tokens.dart';

/// Dynamic theme extension for Race (Red), Drift (Orange), Casual (Blue).
@immutable
class PrxThemeColors extends ThemeExtension<PrxThemeColors> {
  const PrxThemeColors({
    required this.mode,
    required this.accent,
    required this.accentHover,
    required this.accentStrong,
    required this.accentSubtle,
    required this.chassisRim,
    required this.glowAccent,
  });

  final PrxMode mode;
  final Color accent;
  final Color accentHover;
  final Color accentStrong;
  final Color accentSubtle;
  final Color chassisRim;
  final Color glowAccent;

  static const PrxThemeColors race = PrxThemeColors(
    mode: PrxMode.race,
    accent: Color(0xFFD62828),
    accentHover: Color(0xFFE84141),
    accentStrong: Color(0xFF9E1818),
    accentSubtle: Color(0xFF3A1212),
    chassisRim: Color(0xFFC93B1A),
    glowAccent: Color(0x88FF2E2E),
  );

  static const PrxThemeColors drift = PrxThemeColors(
    mode: PrxMode.drift,
    accent: Color(0xFFF57C00),
    accentHover: Color(0xFFFF9820),
    accentStrong: Color(0xFFBC5100),
    accentSubtle: Color(0xFF3D2206),
    chassisRim: Color(0xFFE67012),
    glowAccent: Color(0x88FF9100),
  );

  static const PrxThemeColors casual = PrxThemeColors(
    mode: PrxMode.casual,
    accent: Color(0xFF2B6CF5),
    accentHover: Color(0xFF4D86FF),
    accentStrong: Color(0xFF1A47B8),
    accentSubtle: Color(0xFF102247),
    chassisRim: Color(0xFF2D6AE0),
    glowAccent: Color(0x883B82F6),
  );

  static PrxThemeColors forMode(PrxMode mode) => switch (mode) {
        PrxMode.race => race,
        PrxMode.drift => drift,
        PrxMode.casual => casual,
      };

  @override
  PrxThemeColors copyWith({
    PrxMode? mode,
    Color? accent,
    Color? accentHover,
    Color? accentStrong,
    Color? accentSubtle,
    Color? chassisRim,
    Color? glowAccent,
  }) {
    return PrxThemeColors(
      mode: mode ?? this.mode,
      accent: accent ?? this.accent,
      accentHover: accentHover ?? this.accentHover,
      accentStrong: accentStrong ?? this.accentStrong,
      accentSubtle: accentSubtle ?? this.accentSubtle,
      chassisRim: chassisRim ?? this.chassisRim,
      glowAccent: glowAccent ?? this.glowAccent,
    );
  }

  @override
  PrxThemeColors lerp(ThemeExtension<PrxThemeColors>? other, double t) {
    if (other is! PrxThemeColors) return this;
    return PrxThemeColors(
      mode: t < 0.5 ? mode : other.mode,
      accent: Color.lerp(accent, other.accent, t)!,
      accentHover: Color.lerp(accentHover, other.accentHover, t)!,
      accentStrong: Color.lerp(accentStrong, other.accentStrong, t)!,
      accentSubtle: Color.lerp(accentSubtle, other.accentSubtle, t)!,
      chassisRim: Color.lerp(chassisRim, other.chassisRim, t)!,
      glowAccent: Color.lerp(glowAccent, other.glowAccent, t)!,
    );
  }
}

ThemeData buildPrxTheme(PrxMode mode) {
  final prx = PrxThemeColors.forMode(mode);
  return ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: PrxColors.surfaceBase,
    colorScheme: ColorScheme.dark(
      primary: prx.accent,
      secondary: prx.chassisRim,
      surface: PrxColors.surfacePanel,
      error: PrxColors.danger,
      onPrimary: PrxColors.textOnAccent,
      onSurface: PrxColors.textPrimary,
    ),
    extensions: <ThemeExtension<dynamic>>[prx],
    splashColor: prx.accent.withValues(alpha: 0.18),
    highlightColor: Colors.transparent,
  );
}

extension PrxThemeContext on BuildContext {
  PrxThemeColors get prx =>
      Theme.of(this).extension<PrxThemeColors>() ?? PrxThemeColors.race;
}
