import 'strings_en.dart';

enum AppLanguage {
  en('English', stringsEn);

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

  String time(DateTime d) {
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${tr(d.hour < 12 ? 'am' : 'pm')}';
  }

  String hour(DateTime d) =>
      '${d.hour % 12 == 0 ? 12 : d.hour % 12} ${tr(d.hour < 12 ? 'am' : 'pm')}';

  String stamp(DateTime d) => '${date(d)}, ${time(d)}';
  String weekday(DateTime d) => tr('day${d.weekday}');
}
