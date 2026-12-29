import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/weather.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/motion.dart';
import '../widgets/sky_painter.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  int _at = 0;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final report = app.weather;
    if (report == null) return _NoWeather(loading: app.weatherLoading);

    final moment = report.moments[math.min(_at, report.moments.length - 1)];
    final top = MediaQuery.paddingOf(context).top;
    final sky = top + 330.0;
    return RefreshIndicator(
      color: AppColors.text,
      backgroundColor: AppColors.pressed,
      onRefresh: app.refreshWeather,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SizedBox(
            height: sky,
            child: Stack(
              children: [
                // The drawing keeps its side in every language.
                Positioned.fill(
                  bottom: 26,
                  child: AnimatedSwitcher(
                    duration: Motion.of(context, Motion.sky),
                    child: SkyScene(
                      moment,
                      key: ValueKey((moment.sky, moment.isDay)),
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  top: top + 16,
                  child: _Now(moment),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 0,
                  child: _HourPicker(
                    moments: report.moments,
                    selected: _at,
                    onPick: (i) => setState(() => _at = i),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(context.tr('nextDays'), style: AppText.strong),
                ),
                const SizedBox(height: 8),
                for (final day in report.days) _DayRow(day, report.days),
                const SizedBox(height: 12),
                Text(
                  context.tr(
                    report.fromSaved ? 'weatherSaved' : 'weatherSource',
                    {'time': context.lang.stamp(report.fetchedAt)},
                  ),
                  style: AppText.small,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Now extends StatelessWidget {
  const _Now(this.moment);

  final HourWeather moment;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        context.tr('weatherAt', {'name': context.tr(context.app.barrage.id)}),
        style: AppText.sans(17, weight: 500),
      ),
      TweenAnimationBuilder<double>(
        tween: Tween(end: moment.temperature.toDouble()),
        duration: Motion.of(context, Motion.sky),
        builder: (context, v, _) => Text(
          '${v.round()}°',
          textDirection: TextDirection.ltr,
          style: AppText.serif(104),
        ),
      ),
      Text(context.tr(moment.key), style: AppText.sans(18, weight: 600)),
      const SizedBox(height: 2),
      Text(
        context.tr('windHumidity', {
          'wind': moment.wind,
          'humidity': moment.humidity,
        }),
        style: AppText.sans(15, color: const Color(0xFFC4C4C8)),
      ),
    ],
  );
}

class _HourPicker extends StatelessWidget {
  const _HourPicker({
    required this.moments,
    required this.selected,
    required this.onPick,
  });

  final List<HourWeather> moments;
  final int selected;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        for (final (i, moment) in moments.indexed)
          Expanded(
            child: Pressable(
              onTap: () => onPick(i),
              selected: i == selected,
              child: AnimatedContainer(
                duration: Motion.of(context, Motion.small),
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == selected ? AppColors.border : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  i == 0
                      ? context.tr('now', {
                          'hour': context.lang.hour(moment.time),
                        })
                      : context.lang.hour(moment.time),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.sans(14.5),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// One day, with a bar placed on the week's coldest-to-hottest range.
class _DayRow extends StatelessWidget {
  const _DayRow(this.day, this.week);

  final DayWeather day;
  final List<DayWeather> week;

  @override
  Widget build(BuildContext context) {
    final coldest = week.map((d) => d.low).reduce(math.min);
    final hottest = week.map((d) => d.high).reduce(math.max);
    final range = math.max(1, hottest - coldest);
    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.pressed)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 10,
            child: Text(
              context.lang.weekday(day.date),
              style: AppText.sans(15),
            ),
          ),
          Expanded(
            flex: 9,
            child: Text(context.tr(day.key), style: AppText.quiet),
          ),
          SizedBox(
            width: 34,
            child: Text(
              '${day.low}°',
              textAlign: TextAlign.center,
              style: AppText.quiet,
            ),
          ),
          Expanded(
            flex: 9,
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: AppColors.pressed,
                borderRadius: BorderRadius.circular(3),
              ),
              child: LayoutBuilder(
                builder: (context, box) => Stack(
                  children: [
                    PositionedDirectional(
                      start: (day.low - coldest) / range * box.maxWidth,
                      width: math.max(
                        6,
                        (day.high - day.low) / range * box.maxWidth,
                      ),
                      top: 0,
                      bottom: 0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFFA9AFB0),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            width: 34,
            child: Text(
              '${day.high}°',
              textAlign: TextAlign.center,
              style: AppText.body,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoWeather extends StatelessWidget {
  const _NoWeather({required this.loading});

  final bool loading;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            context.tr(loading ? 'weatherLoading' : 'weatherFailed'),
            style: AppText.serif(28, weight: 400, height: 1.2),
          ),
          if (!loading) ...[
            const SizedBox(height: 8),
            Text(context.tr('weatherHelp'), style: AppText.quiet),
            const SizedBox(height: 20),
            Pressable(
              onTap: context.app.refreshWeather,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.text,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  context.tr('tryAgain'),
                  style: AppText.sans(15, weight: 600, color: AppColors.ground),
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
