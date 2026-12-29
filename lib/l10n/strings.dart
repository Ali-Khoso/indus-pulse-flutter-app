import 'strings_en.dart';
import 'strings_sd.dart';
import 'strings_ur.dart';

enum AppLanguage {
  en('English', stringsEn),
  ur('اردو', stringsUr),
  sd('سنڌي', stringsSd);

  const AppLanguage(this.label, this.strings);

  final String label;
  final Map<String, String> strings;
  bool get rtl => strings['direction'] == 'rtl';

  /// Looks up [key] and fills `{name}` slots from [args].
  String tr(String key, [Map<String, Object> args = const {}]) {
    var text = strings[key] ?? stringsEn[key] ?? key;
    args.forEach((name, value) => text = text.replaceAll('{$name}', '$value'));
    return text;
  }

  String date(DateTime d) => '${d.day} ${tr('month${d.month}')}';

  String time(DateTime d) => _clock(d, minutes: true);
  String hour(DateTime d) => _clock(d, minutes: false);

  /// Urdu and Sindhi name the part of the day instead of using am and pm.
  String _clock(DateTime d, {required bool minutes}) {
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return tr('clock', {
      'part': tr('part${d.hour ~/ 3}'),
      'time': minutes ? '$hour:${d.minute.toString().padLeft(2, '0')}' : hour,
    });
  }

  String stamp(DateTime d) => '${date(d)}, ${time(d)}';
  String weekday(DateTime d) => tr('day${d.weekday}');
}
