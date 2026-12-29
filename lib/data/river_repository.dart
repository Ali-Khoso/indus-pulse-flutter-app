import 'dart:convert';

import 'package:flutter/services.dart';

import 'barrage.dart';

/// Where river readings come from. FFD has no public feed for apps yet, so
/// the only source is the bundled sample; a live one can replace it here.
abstract interface class RiverRepository {
  Future<Map<String, Reading>> latest();
}

class SampleRiverRepository implements RiverRepository {
  const SampleRiverRepository();

  @override
  Future<Map<String, Reading>> latest() async =>
      parse(await rootBundle.loadString('assets/data/sample_readings.json'));

  static Map<String, Reading> parse(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final readAt = DateTime.parse(json['readAt'] as String);
    final checkedAt = DateTime.parse(json['checkedAt'] as String);
    final flows = json['dailyLakhCusecs'] as Map<String, dynamic>;
    return {
      for (final barrage in Barrage.all)
        barrage.id: () {
          final history = [
            for (final v in flows[barrage.id] as List) (v as num).toDouble(),
          ];
          return Reading(
            barrage: barrage,
            lakh: history.last,
            readAt: readAt,
            checkedAt: checkedAt,
            history: history,
          );
        }(),
    };
  }
}
