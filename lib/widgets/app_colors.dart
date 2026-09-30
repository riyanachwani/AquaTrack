import 'package:flutter/material.dart';

/// AquaTrack's "Iris & Coral" palette: a deep iris violet for water and
/// progress, warm coral for actions, mint for goals met, on a soft lilac
/// white (light) or a midnight indigo (dark).
class AppColors {
  const AppColors._();

  // Brand
  static const iris = Color(0xFF5B4BDB);
  static const irisLight = Color(0xFF8E7CFF);
  static const irisDeep = Color(0xFF2E2378);
  static const coral = Color(0xFFFF6F61);
  static const coralSoft = Color(0xFFFFE3DF);
  static const mint = Color(0xFF2EC4A6);
  static const ink = Color(0xFF1E1A3C);

  // Light surfaces
  static const lilacWhite = Color(0xFFFBFAFF);
  static const lilacMist = Color(0xFFF3F0FE);
  static const lilacCard = Color(0xFFECE8FC);
  static const mutedInk = Color(0xFF5D5980);
  static const outlineLight = Color(0xFFD4CFEE);

  // Dark surfaces
  static const midnight = Color(0xFF121027);
  static const midnightRaised = Color(0xFF1B1838);
  static const midnightCard = Color(0xFF26214A);
  static const mutedLilac = Color(0xFFABA6D1);
  static const outlineDark = Color(0xFF3B3566);

  /// Gradient used for the water, headers and the splash screen.
  static const waterGradient = [Color(0xFF7A68F5), iris];
  static const headerGradient = [iris, irisDeep];
}
