import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:indus_pulse/data/barrage.dart';
import 'package:indus_pulse/data/weather.dart';
import 'package:indus_pulse/data/weather_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // A real answer from Open-Meteo, saved at 4:15 am on 30 December 2026.
  final answer = File('test/data/open_meteo_guddu.json').readAsStringSync();
  WeatherRepository online() => WeatherRepository(
    client: MockClient((_) async => http.Response(answer, 200)),
  );
  WeatherRepository broken(Future<http.Response> Function() reply) =>
      WeatherRepository(client: MockClient((_) => reply()));

  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('reads now, the next three-hour marks and five days', () async {
    final report = (await online().load(Barrage.guddu))!;
    expect(report.fromSaved, isFalse);
    expect(report.now.temperature, 8);
    expect(report.now.key, 'clearNight');
    expect([for (final m in report.later) m.time.hour], [6, 9]);
    expect(report.days, hasLength(5));
    expect(report.days.every((d) => d.low <= d.high), isTrue);
  });

  test('offline shows the saved copy with the time it was saved', () async {
    final live = (await online().load(Barrage.guddu))!;
    final saved = (await broken(
      () async => throw const SocketException('offline'),
    ).load(Barrage.guddu))!;
    expect(saved.fromSaved, isTrue);
    expect(saved.fetchedAt, live.fetchedAt);
    expect(saved.now.temperature, live.now.temperature);
  });

  test('one barrage never shows the saved weather of another', () async {
    await online().load(Barrage.guddu);
    final kotri = await broken(() async => http.Response('busy', 503))
        .load(Barrage.kotri);
    expect(kotri, isNull);
  });

  test('an unreadable answer is not saved over a good one', () async {
    await online().load(Barrage.guddu);
    final report = await broken(() async => http.Response('{"oops":1}', 200))
        .load(Barrage.guddu);
    expect(report!.fromSaved, isTrue);
  });

  test('groups weather codes into skies', () {
    expect(skyOf(0), Sky.clear);
    expect(skyOf(3), Sky.cloudy);
    expect(skyOf(45), Sky.fog);
    expect(skyOf(61), Sky.rain);
    expect(skyOf(81), Sky.rain);
    expect(skyOf(95), Sky.storm);
  });
}
