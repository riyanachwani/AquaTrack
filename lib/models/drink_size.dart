import 'package:aquatrack/widgets/water.dart';

/// The containers offered for one-tap logging on the home screen.
class DrinkSize {
  final String label;
  final int ml;

  /// Asset path saved with each drink, kept so older logs still match.
  final String image;

  /// How the container is drawn.
  final Vessel vessel;

  const DrinkSize(this.label, this.ml, this.image, this.vessel);

  static const presets = [
    DrinkSize('Sip', 100, 'assets/images/water-drop.png', Vessel.drop),
    DrinkSize('Glass', 250, 'assets/images/glass1.png', Vessel.glass),
    DrinkSize('Bottle', 500, 'assets/images/bottle.png', Vessel.bottle),
    DrinkSize('Jar', 750, 'assets/images/jar.png', Vessel.jar),
    DrinkSize(
        'Big bottle', 1000, 'assets/images/water-bottle.png', Vessel.bigBottle),
    DrinkSize('Jug', 2000, 'assets/images/large.png', Vessel.jug),
  ];

  /// Name for a logged drink, from the icon it was saved with.
  static String labelFor(String image) {
    for (final p in presets) {
      if (p.image == image) return p.label;
    }
    return 'Water';
  }

  /// Shape for a logged drink, from the icon it was saved with.
  static Vessel vesselFor(String image) {
    for (final p in presets) {
      if (p.image == image) return p.vessel;
    }
    return Vessel.glass;
  }

  /// The smallest preset that holds [ml], or the largest one. Used to
  /// draw and name a custom amount.
  static DrinkSize closest(int ml) {
    for (final p in presets) {
      if (p.ml >= ml) return p;
    }
    return presets.last;
  }
}
