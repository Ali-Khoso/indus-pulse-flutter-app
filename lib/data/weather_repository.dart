import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'barrage.dart';
import 'weather.dart';

/// Live weather from Open-Meteo, which is free for non-commercial apps.
/// The last good answer is saved for when the phone is offline.
class WeatherRepository {
  WeatherRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _fields =
      'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m,is_day';

  static Uri urlFor(Barrage barrage) =>
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': '${barrage.latitude}',
        'longitude': '${barrage.longitude}',
        'current': _fields,
        'hourly': _fields,
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
        'timezone': 'Asia/Karachi',
        'forecast_days': '5',
      });

  /// Null when there is neither a connection nor a saved copy.
  Future<WeatherReport?> load(Barrage barrage) async {
    final store = await SharedPreferences.getInstance();
    final key = 'weather.${barrage.id}';
    try {
      final response = await _client
          .get(urlFor(barrage))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw http.ClientException('Status ${response.statusCode}');
      }
      final fetchedAt = DateTime.now();
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final report = WeatherReport.fromJson(json, fetchedAt: fetchedAt);
      await store.setString(
        key,
        jsonEncode({'at': fetchedAt.toIso8601String(), 'forecast': json}),
      );
      return report;
    } catch (_) {
      // Offline, slow or an unreadable answer: fall back to the saved copy.
      return _saved(store.getString(key));
    }
  }

  WeatherReport? _saved(String? source) {
    if (source == null) return null;
    try {
      final json = jsonDecode(source) as Map<String, dynamic>;
      return WeatherReport.fromJson(
        json['forecast'] as Map<String, dynamic>,
        fetchedAt: DateTime.parse(json['at'] as String),
        fromSaved: true,
      );
    } catch (_) {
      return null;
    }
  }
}
