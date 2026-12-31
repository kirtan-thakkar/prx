import 'package:flutter/material.dart';

enum PrxMode { race, drift, casual }

extension PrxModeX on PrxMode {
  String get label => switch (this) {
        PrxMode.race => 'RACE',
        PrxMode.drift => 'DRIFT',
        PrxMode.casual => 'CASUAL',
      };

  IconData get icon => switch (this) {
        PrxMode.race => Icons.flag_rounded,
        PrxMode.drift => Icons.directions_car_filled_rounded,
        PrxMode.casual => Icons.air_rounded,
      };
}

class PrxColors {
  const PrxColors._();

  // Shared surfaces
  static const Color surfaceBase = Color(0xFF000000);
  static const Color surfaceSunken = Color(0xFF0B0D12);
  static const Color surfaceTab = Color(0xFF171A21);
  static const Color surfaceRaised = Color(0xFF1E222B);
  static const Color surfacePanel = Color(0xFF141820);
  static const Color surfaceDisabled = Color(0xFF23262E);
  static const Color surfaceScrim = Color(0xCC000000);
  static const Color surfaceInverse = Color(0xFFFFFFFF);
  static const Color chassisNavy = Color(0xFF314461);
  static const Color chassisSlate = Color(0xFF536A8E);
  static const Color chassisDark = Color(0xFF1E2531);

  // Status
  static const Color danger = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFB300);
  static const Color success = Color(0xFF1ED760);
  static const Color telemetryYellow = Color(0xFFF5B731);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB4B9C4);
  static const Color textTertiary = Color(0xFF7B8394);
  static const Color textDisabled = Color(0xFF565D6B);
  static const Color textOnAccent = Color(0xFFFFFFFF);
  static const Color textOnWarning = Color(0xFF0A0A0A);

  // Borders
  static const Color borderDefault = Color(0xFF2B313D);
  static const Color borderSubtle = Color(0xFF1D222B);
  static const Color borderStrong = Color(0xFFFFFFFF);
}

class PrxSpacing {
  const PrxSpacing._();

  static const double s0 = 0;
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

class PrxRadii {
  const PrxRadii._();

  static const double none = 0;
  static const double sm = 4;
  static const double md = 8;
  static const double lg = 12;
  static const double chamfer = 16;
  static const double full = 999;
}

class PrxSizes {
  const PrxSizes._();

  static const double touchMin = 48;
  static const double touchComfort = 56;
  static const double controlPrimary = 96;
  static const double icon = 24;
  static const double iconSm = 16;
  static const double strokeDefault = 1;
  static const double strokeFocus = 2;
  static const double disabledOpacity = 0.4;
}
