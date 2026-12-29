enum Sky { clear, cloudy, fog, rain, storm }

/// Groups Open-Meteo's WMO weather codes into the skies the app can draw.
Sky skyOf(int code) => switch (code) {
  0 || 1 => Sky.clear,
  45 || 48 => Sky.fog,
  >= 51 && <= 67 || >= 80 && <= 82 => Sky.rain,
  >= 95 => Sky.storm,
  _ => Sky.cloudy,
};

class HourWeather {
  const HourWeather({
    required this.time,
    required this.temperature,
    required this.wind,
    required this.humidity,
    required this.sky,
    required this.isDay,
  });

  final DateTime time;
  final int temperature;
  final int wind;
  final int humidity;
  final Sky sky;
  final bool isDay;

  /// Key of the word for this sky.
  String get key =>
      sky == Sky.clear ? (isDay ? 'clearDay' : 'clearNight') : sky.name;
}

class DayWeather {
  const DayWeather(this.date, this.sky, this.low, this.high);

  final DateTime date;
  final Sky sky;
  final int low;
  final int high;

  String get key => sky == Sky.clear ? 'clearDay' : sky.name;
}

class WeatherReport {
  const WeatherReport({
    required this.fetchedAt,
    required this.now,
    required this.later,
    required this.days,
    this.fromSaved = false,
  });

  final DateTime fetchedAt;
  final HourWeather now;

  /// The next two three-hour marks, such as 6 pm and 9 pm.
  final List<HourWeather> later;
  final List<DayWeather> days;

  /// True when the phone was offline and this is the last saved copy.
  final bool fromSaved;

  List<HourWeather> get moments => [now, ...later];

  /// Reads an Open-Meteo forecast. All its times are already in Pakistan time.
  factory WeatherReport.fromJson(
    Map<String, dynamic> json, {
    required DateTime fetchedAt,
    bool fromSaved = false,
  }) {
    HourWeather moment(Map<String, dynamic> from, [int? i]) {
      num at(String key) => (i == null ? from[key] : from[key][i]) as num;
      return HourWeather(
        time: DateTime.parse((i == null ? from['time'] : from['time'][i])),
        temperature: at('temperature_2m').round(),
        wind: at('wind_speed_10m').round(),
        humidity: at('relative_humidity_2m').round(),
        sky: skyOf(at('weather_code').toInt()),
        isDay: at('is_day') == 1,
      );
    }

    final now = moment(json['current'] as Map<String, dynamic>);
    final hourly = json['hourly'] as Map<String, dynamic>;
    final soonest = now.time.add(const Duration(hours: 1));
    final later = <HourWeather>[];
    for (var i = 0; i < (hourly['time'] as List).length; i++) {
      final time = DateTime.parse(hourly['time'][i] as String);
      if (time.hour % 3 != 0 || time.isBefore(soonest)) continue;
      later.add(moment(hourly, i));
      if (later.length == 2) break;
    }

    final daily = json['daily'] as Map<String, dynamic>;
    return WeatherReport(
      fetchedAt: fetchedAt,
      fromSaved: fromSaved,
      now: now,
      later: later,
      days: [
        for (var i = 0; i < (daily['time'] as List).length && i < 5; i++)
          DayWeather(
            DateTime.parse(daily['time'][i] as String),
            skyOf((daily['weather_code'][i] as num).toInt()),
            (daily['temperature_2m_min'][i] as num).round(),
            (daily['temperature_2m_max'][i] as num).round(),
          ),
      ],
    );
  }
}
