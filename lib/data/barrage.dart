import 'flood_level.dart';

/// A barrage on the Indus in Sindh. Flows are in lakh cusecs (100,000 cusecs).
class Barrage {
  const Barrage(this.id, this.latitude, this.longitude, this.limits);

  final String id;
  final double latitude;
  final double longitude;

  /// FFD limits for low, medium, high, very high and exceptional flood.
  final List<double> limits;

  static const guddu = Barrage('guddu', 28.418, 69.716, [2, 3.5, 5, 7, 9]);
  static const sukkur = Barrage('sukkur', 27.680, 68.845, [2, 3.5, 5, 7, 9]);
  static const kotri = Barrage('kotri', 25.442, 68.316, [2, 3, 4.5, 6.5, 8]);

  /// In the order the river reaches them.
  static const all = [guddu, sukkur, kotri];
}

enum Trend { rising, falling, steady, unknown }

class Reading {
  const Reading({
    required this.barrage,
    required this.lakh,
    required this.readAt,
    required this.checkedAt,
    required this.history,
  });

  final Barrage barrage;

  /// Null when no number has arrived.
  final double? lakh;
  final DateTime readAt;

  /// When the source was last asked, which may be later than [readAt].
  final DateTime checkedAt;

  /// Daily flow, oldest first, ending on the day of [readAt].
  final List<double> history;

  FloodLevel get level => FloodLevel.of(lakh, barrage.limits);
  bool get isMissing => level == FloodLevel.none;
  bool get isOld => daysOld >= 1;
  int get daysOld => checkedAt.difference(readAt).inDays;

  Trend get trend {
    if (isMissing || history.length < 2) return Trend.unknown;
    final change = history.last - history[history.length - 2];
    if (change.abs() < 0.03) return Trend.steady;
    return change > 0 ? Trend.rising : Trend.falling;
  }
}
