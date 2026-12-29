import 'dart:convert';

import 'package:flutter/services.dart';

import 'barrage.dart';

/// Where river readings come from. FFD has no public feed for apps yet, so
/// the only source is the bundled sample; a live one can replace it here.
abstract interface class RiverRepository {
  Future<Map<String, Reading>> latest();
}

/// The three cases every screen must explain honestly.
enum SampleMode { current, old, missing }

class SampleRiverRepository implements RiverRepository {
  const SampleRiverRepository([this.mode = SampleMode.current]);

  final SampleMode mode;

  @override
  Future<Map<String, Reading>> latest() async => parse(
    await rootBundle.loadString('assets/data/sample_readings.json'),
    mode,
  );

  static Map<String, Reading> parse(
    String source, [
    SampleMode mode = SampleMode.current,
  ]) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final checkedAt = DateTime.parse(json['checkedAt'] as String);
    final flows = json['dailyLakhCusecs'] as Map<String, dynamic>;

    // An old reading is the same week, but nothing has arrived for two days.
    final lateBy = Duration(days: mode == SampleMode.old ? 2 : 0);
    final readAt = DateTime.parse(json['readAt'] as String).subtract(lateBy);

    Reading readingFor(Barrage barrage) {
      final history = [
        for (final v in flows[barrage.id] as List) (v as num).toDouble(),
      ];
      return Reading(
        barrage: barrage,
        lakh: mode == SampleMode.missing ? null : history.last,
        readAt: readAt,
        checkedAt: checkedAt,
        history: history,
      );
    }

    return {for (final b in Barrage.all) b.id: readingFor(b)};
  }
}
