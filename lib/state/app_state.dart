import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/barrage.dart';
import '../data/river_repository.dart';
import '../data/weather.dart';
import '../data/weather_repository.dart';
import '../l10n/strings.dart';

/// Everything the screens share: chosen barrage, tab, language and readings.
class AppState extends ChangeNotifier {
  AppState({WeatherRepository? weatherSource})
    : _weatherSource = weatherSource ?? WeatherRepository();

  RiverRepository _river = const SampleRiverRepository();
  SampleMode sampleMode = SampleMode.current;
  final WeatherRepository _weatherSource;

  AppLanguage language = AppLanguage.en;
  Barrage barrage = Barrage.guddu;
  int tab = 0;
  Map<String, Reading> _readings = const {};
  final Map<String, WeatherReport> _weather = {};
  final Set<String> _loadingWeather = {};

  bool get isReady => _readings.isNotEmpty;
  Reading readingOf(Barrage b) => _readings[b.id]!;
  Reading get reading => readingOf(barrage);

  /// Weather at the chosen barrage, once it has arrived.
  WeatherReport? get weather => _weather[barrage.id];
  bool get weatherLoading => _loadingWeather.contains(barrage.id);

  Future<void> start() async {
    final store = await SharedPreferences.getInstance();
    language =
        AppLanguage.values.asNameMap()[store.getString('language')] ??
        AppLanguage.en;
    _readings = await _river.latest();
    notifyListeners();
    await refreshWeather();
  }

  /// Lets people see how an old or missing reading is shown.
  Future<void> showSample(SampleMode mode) async {
    sampleMode = mode;
    _river = SampleRiverRepository(mode);
    _readings = await _river.latest();
    notifyListeners();
  }

  Future<void> refreshWeather() async {
    final place = barrage;
    if (!_loadingWeather.add(place.id)) return;
    notifyListeners();
    final report = await _weatherSource.load(place);
    _loadingWeather.remove(place.id);
    if (report != null) _weather[place.id] = report;
    notifyListeners();
  }

  void selectBarrage(Barrage value) {
    if (value == barrage) return;
    barrage = value;
    notifyListeners();
    if (weather == null) refreshWeather();
  }

  Future<void> setLanguage(AppLanguage value) async {
    if (value == language) return;
    language = value;
    notifyListeners();
    final store = await SharedPreferences.getInstance();
    await store.setString('language', value.name);
  }

  void openTab(int value) {
    if (value == tab) return;
    tab = value;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

extension AppContext on BuildContext {
  AppState get app => AppScope.of(this);
  AppLanguage get lang => app.language;
  String tr(String key, [Map<String, Object> args = const {}]) =>
      lang.tr(key, args);
}
