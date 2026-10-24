/// The quick-add containers offered on the home screen.
class DrinkSize {
  final String label;
  final int ml;
  final String image;

  const DrinkSize(this.label, this.ml, this.image);

  static const presets = [
    DrinkSize('Sip', 100, 'assets/images/water-drop.png'),
    DrinkSize('Glass', 250, 'assets/images/glass1.png'),
    DrinkSize('Bottle', 500, 'assets/images/bottle.png'),
    DrinkSize('Jar', 750, 'assets/images/jar.png'),
    DrinkSize('Big bottle', 1000, 'assets/images/water-bottle.png'),
    DrinkSize('Jug', 2000, 'assets/images/large.png'),
  ];

  /// Name for a logged drink, from the icon it was saved with.
  static String labelFor(String image) {
    for (final p in presets) {
      if (p.image == image) return p.label;
    }
    return 'Water';
  }
}
