import 'dart:ui';

/// FFD's flood stages, plus [none] for a missing reading.
enum FloodLevel {
  none('noReading', Color(0xFF6E6E73)),
  normal('normal', Color(0xFF8DA9A3)),
  low('low', Color(0xFFCDBB6A)),
  medium('medium', Color(0xFFCE9150)),
  high('high', Color(0xFFCF6B47)),
  veryHigh('veryHigh', Color(0xFFB84A45)),
  exceptional('exceptional', Color(0xFF8E3A56));

  const FloodLevel(this.key, this.color);

  /// Key of the word that must always be shown beside [color].
  final String key;
  final Color color;

  /// The five stages that have a limit, lowest first.
  static const stages = [low, medium, high, veryHigh, exceptional];

  /// A missing or zero flow is "no reading", never "normal": FFD's page can
  /// show 0 when no number has arrived.
  static FloodLevel of(double? lakh, List<double> limits) {
    if (lakh == null || lakh <= 0) return none;
    var level = normal;
    for (var i = 0; i < limits.length; i++) {
      if (lakh >= limits[i]) level = stages[i];
    }
    return level;
  }
}
