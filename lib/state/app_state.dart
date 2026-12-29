import 'package:flutter/widgets.dart';

import '../data/barrage.dart';
import '../data/river_repository.dart';
import '../l10n/strings.dart';

/// Everything the screens share: chosen barrage, tab, language and readings.
class AppState extends ChangeNotifier {
  AppState({this.river = const SampleRiverRepository()});

  final RiverRepository river;

  AppLanguage language = AppLanguage.en;
  Barrage barrage = Barrage.guddu;
  int tab = 0;
  Map<String, Reading> _readings = const {};

  bool get isReady => _readings.isNotEmpty;
  Reading readingOf(Barrage b) => _readings[b.id]!;
  Reading get reading => readingOf(barrage);

  Future<void> start() async {
    _readings = await river.latest();
    notifyListeners();
  }

  void selectBarrage(Barrage value) {
    if (value == barrage) return;
    barrage = value;
    notifyListeners();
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
