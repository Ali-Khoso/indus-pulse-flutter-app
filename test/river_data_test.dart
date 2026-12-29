import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:indus_pulse/data/barrage.dart';
import 'package:indus_pulse/data/flood_level.dart';
import 'package:indus_pulse/data/river_repository.dart';

void main() {
  FloodLevel guddu(double? v) => FloodLevel.of(v, Barrage.guddu.limits);

  test('zero or no number is never called normal', () {
    expect(guddu(null), FloodLevel.none);
    expect(guddu(0), FloodLevel.none);
    expect(guddu(-1), FloodLevel.none);
  });

  test('a stage begins exactly at its limit', () {
    expect(guddu(1.99), FloodLevel.normal);
    expect(guddu(2), FloodLevel.low);
    expect(guddu(3.49), FloodLevel.low);
    expect(guddu(3.5), FloodLevel.medium);
    expect(guddu(5), FloodLevel.high);
    expect(guddu(7), FloodLevel.veryHigh);
    expect(guddu(12), FloodLevel.exceptional);
  });

  test('Kotri uses its own lower limits', () {
    expect(FloodLevel.of(3, Barrage.kotri.limits), FloodLevel.medium);
    expect(FloodLevel.of(3, Barrage.sukkur.limits), FloodLevel.low);
  });

  test('old and missing readings say so', () {
    final source = File('assets/data/sample_readings.json').readAsStringSync();
    final old = SampleRiverRepository.parse(source, SampleMode.old)['guddu']!;
    expect(old.isOld, isTrue);
    expect(old.daysOld, 2);
    final gone = SampleRiverRepository.parse(
      source,
      SampleMode.missing,
    )['guddu']!;
    expect(gone.isMissing, isTrue);
    expect(gone.trend, Trend.unknown);
  });

  group('sample file', () {
    final readings = SampleRiverRepository.parse(
      File('assets/data/sample_readings.json').readAsStringSync(),
    );

    test('has a week of flow for every barrage', () {
      for (final b in Barrage.all) {
        expect(readings[b.id]!.history, hasLength(7));
        expect(readings[b.id]!.isOld, isFalse);
      }
    });

    test('gives the levels and trends in the design', () {
      expect(readings['guddu']!.level, FloodLevel.medium);
      expect(readings['guddu']!.trend, Trend.rising);
      expect(readings['sukkur']!.level, FloodLevel.low);
      expect(readings['kotri']!.level, FloodLevel.normal);
      expect(readings['kotri']!.trend, Trend.steady);
    });
  });
}
