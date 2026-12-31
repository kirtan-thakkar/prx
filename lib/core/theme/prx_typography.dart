import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'prx_tokens.dart';

/// Matches PRX — Design System typography hierarchy.
/// Note: Paladins Semi-Italic is licensed; Chakra Petch italic is used as
/// the open-source slanted racing display fallback until the licensed file
/// is dropped into assets/fonts/.
class PrxTypography {
  const PrxTypography._();

  static TextStyle _display({
    required double size,
    required double height,
    FontWeight weight = FontWeight.w700,
    Color color = PrxColors.textPrimary,
    double letterSpacing = 0.8,
  }) {
    return GoogleFonts.chakraPetch(
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      fontStyle: FontStyle.italic,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextStyle _body({
    required double size,
    required double height,
    FontWeight weight = FontWeight.w400,
    Color color = PrxColors.textPrimary,
    double letterSpacing = 0.1,
  }) {
    return GoogleFonts.sora(
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  // Display / Headings
  static TextStyle hero({Color color = PrxColors.textPrimary}) =>
      _display(size: 56, height: 58, color: color, letterSpacing: 1.5);

  static TextStyle title({Color color = PrxColors.textPrimary}) =>
      _display(size: 26, height: 30, color: color, letterSpacing: 1.2);

  static TextStyle overlayHeading({Color color = PrxColors.textPrimary}) =>
      _display(size: 22, height: 26, color: color, letterSpacing: 1.0);

  static TextStyle sectionHeading({Color color = PrxColors.textPrimary}) =>
      _display(size: 16, height: 20, color: color, letterSpacing: 0.9);

  static TextStyle button({Color color = PrxColors.textOnAccent}) =>
      _display(size: 14, height: 18, color: color, letterSpacing: 0.8);

  static TextStyle tab({Color color = PrxColors.textPrimary}) =>
      _display(size: 13, height: 16, color: color, letterSpacing: 0.8);

  static TextStyle telemetryValue({Color color = PrxColors.telemetryYellow}) =>
      _display(size: 32, height: 36, color: color, letterSpacing: 2.0);

  // Body / Secondary
  static TextStyle caption({Color color = PrxColors.textSecondary}) =>
      _body(size: 11, height: 14, weight: FontWeight.w600, color: color, letterSpacing: 0.6);

  static TextStyle telemetryChip({Color color = PrxColors.textPrimary}) =>
      _body(size: 12, height: 16, weight: FontWeight.w600, color: color, letterSpacing: 0.3);

  static TextStyle body({Color color = PrxColors.textPrimary}) =>
      _body(size: 14, height: 20, weight: FontWeight.w400, color: color);

  static TextStyle bodyStrong({Color color = PrxColors.textPrimary}) =>
      _body(size: 14, height: 20, weight: FontWeight.w600, color: color);

  static TextStyle meta({Color color = PrxColors.textSecondary}) =>
      _body(size: 12, height: 16, weight: FontWeight.w300, color: color);
}
