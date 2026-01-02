import 'package:flutter/material.dart';

/// AquaTrack's "Lagoon" palette. The water itself carries the colour: a
/// turquoise that deepens towards the bottom of the glass, on a pale foam
/// background by day and a deep abyss teal at night. A warm sun yellow is
/// kept for the few moments worth celebrating, like a goal reached.
class AppColors {
  const AppColors._();

  // Water
  static const turquoise = Color(0xFF2BD9C6);
  static const lagoon = Color(0xFF0B8F94);
  static const lagoonDeep = Color(0xFF07626C);
  static const lagoonInk = Color(0xFF066A70);

  // Light surfaces
  static const foam = Color(0xFFEFF8F5);
  static const shell = Color(0xFFFFFFFF);
  static const mist = Color(0xFFDDEFEA);
  static const ink = Color(0xFF06292D);
  static const mutedInk = Color(0xFF4C6B6D);
  static const hairline = Color(0xFFC6DDD8);

  // Dark surfaces
  static const abyss = Color(0xFF031A1E);
  static const deep = Color(0xFF07272C);
  static const deepRaised = Color(0xFF0C353B);
  static const glow = Color(0xFF7FF2E3);
  static const mutedFoam = Color(0xFF8FB5B2);
  static const hairlineDark = Color(0xFF1C4A50);

  // Accents
  static const sun = Color(0xFFFFCF3F);
  static const alert = Color(0xFFE5484D);

  /// Water from its surface down to the bottom of the glass.
  static const waterLight = [Color(0xFF45E3CF), Color(0xFF0B8F94)];
  static const waterDark = [Color(0xFF2CCFBE), Color(0xFF055661)];

  static List<Color> water(Brightness brightness) =>
      brightness == Brightness.dark ? waterDark : waterLight;
}
