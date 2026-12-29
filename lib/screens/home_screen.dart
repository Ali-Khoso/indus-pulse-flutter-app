import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

import '../data/barrage.dart';
import '../data/weather.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import '../widgets/sample_sheet.dart';
import '../widgets/water.dart';
import 'barrage_screen.dart';

/// The whole screen is a gauge: the water stands at the barrage's flow.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Top of the scale, in lakh cusecs (exceptional flood at Guddu and Sukkur).
  static const _scaleTop = 9.0;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final reading = app.reading;
    final top = MediaQuery.paddingOf(context).top;
    return LayoutBuilder(
      builder: (context, box) {
        final highest = top + 150;
        final lowest = box.maxHeight - 60;
        double yOf(double lakh) =>
            lowest - (lakh / _scaleTop).clamp(0, 1) * (lowest - highest);
        final level = yOf(reading.isMissing ? 0 : reading.lakh!);

        return Stack(
          children: [
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                // Water starts empty and rises to the reading.
                tween: Tween(begin: lowest, end: level),
                duration: Motion.of(context, Motion.water),
                curve: Motion.curve,
                builder: (context, y, _) =>
                    Water(level: y, line: reading.level.color),
              ),
            ),
            for (final (i, limit) in reading.barrage.limits.indexed)
              AnimatedPositionedDirectional(
                key: ValueKey('tick$i'),
                duration: Motion.of(context, Motion.open),
                curve: Motion.curve,
                end: 0,
                top: yOf(limit) - 10,
                child: _Tick(
                  '${context.tr('tick$i')} ${shortNumber(limit)}',
                  passed: !reading.isMissing && reading.lakh! >= limit,
                ),
              ),
            PositionedDirectional(
              start: 24,
              end: 16,
              top: top + 8,
              child: const _Header(),
            ),
            PositionedDirectional(
              start: 24,
              end: 24,
              top: top + 68,
              child: const _BarrageTabs(),
            ),
            PositionedDirectional(
              start: 24,
              end: 132,
              top: top + 138,
              child: _Flow(
                reading,
                key: const ValueKey('flow'),
                // Short phones, such as the iPhone SE, need the room.
                compact: box.maxHeight < 660,
              ),
            ),
            PositionedDirectional(
              start: 16,
              end: 16,
              bottom: 16,
              child: _InfoCard(reading, key: const ValueKey('info')),
            ),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              context.tr('appName'),
              style: AppText.serif(28, weight: 400),
            ),
          ),
        ),
        for (final language in AppLanguage.values) _LanguageButton(language),
      ],
    ),
  );
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton(this.language);

  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final active = context.lang == language;
    return Pressable(
      onTap: () => context.app.setLanguage(language),
      selected: active,
      child: Container(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        child: Text(
          language.label,
          style: AppText.sans(
            14.5,
            weight: active ? 600 : 400,
            color: active ? AppColors.text : AppColors.quiet,
          ),
        ),
      ),
    );
  }
}

class _BarrageTabs extends StatelessWidget {
  const _BarrageTabs();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (final barrage in Barrage.all)
            Expanded(
              child: Pressable(
                onTap: () => app.selectBarrage(barrage),
                selected: barrage == app.barrage,
                child: AnimatedContainer(
                  duration: Motion.of(context, Motion.small),
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: barrage == app.barrage
                        ? AppColors.border
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    context.tr(barrage.id),
                    style: AppText.sans(
                      15,
                      weight: 500,
                      color: barrage == app.barrage
                          ? AppColors.text
                          : AppColors.quiet,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Flow extends StatelessWidget {
  const _Flow(this.reading, {super.key, required this.compact});

  final Reading reading;

  /// Smaller number, with the exact cusecs left to the details screen.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final missing = reading.isMissing;
    final numberSize = compact ? 60.0 : 104.0;
    final String note;
    if (missing) {
      note = context.tr('notSafe');
    } else if (reading.isOld) {
      note = context.tr('oldReading', {'days': reading.daysOld});
    } else {
      note = context.tr('since', {'trend': context.tr(reading.trend.name)});
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('barrage', {'name': context.tr(reading.barrage.id)}),
          style: AppText.sans(17, weight: 500),
        ),
        // Already far larger than body text, so it does not scale further.
        MediaQuery.withNoTextScaling(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: missing
                ? Text('– –', style: AppText.serif(numberSize))
                : CountUp(reading.lakh!, style: AppText.serif(numberSize)),
          ),
        ),
        if (!compact) ...[
          const SizedBox(height: 6),
          Text(
            missing
                ? context.tr('noNumber')
                : context.tr('lakhFull', {'full': fullCusecs(reading.lakh!)}),
            style: AppText.quiet,
          ),
          const SizedBox(height: 10),
        ] else if (!missing)
          Text(context.tr('lakhCusecs'), style: AppText.quiet),
        StatusLabel(reading.level, size: 18),
        const SizedBox(height: 4),
        Text(note, style: AppText.quiet),
      ],
    );
  }
}

/// Counts to [value] while the water rises.
class CountUp extends StatelessWidget {
  const CountUp(this.value, {super.key, required this.style});

  final double value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value),
    duration: Motion.of(context, Motion.water),
    curve: Motion.curve,
    builder: (context, v, _) => Text(
      v.toStringAsFixed(2),
      semanticsLabel: value.toStringAsFixed(2),
      textDirection: TextDirection.ltr,
      style: style,
    ),
  );
}

class _Tick extends StatelessWidget {
  const _Tick(this.label, {required this.passed});

  final String label;
  final bool passed;

  @override
  Widget build(BuildContext context) {
    final color = passed ? AppColors.text : AppColors.quiet;
    return SizedBox(
      height: 20,
      child: Row(
        children: [
          Text(label, style: AppText.sans(12.5, color: color)),
          const SizedBox(width: 8),
          Container(width: 18, height: 1.5, color: color),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard(this.reading, {super.key});

  final Reading reading;

  @override
  Widget build(BuildContext context) => OpenContainer(
    tappable: false,
    transitionDuration: Motion.of(context, Motion.open),
    closedElevation: 0,
    openElevation: 0,
    closedColor: AppColors.card,
    middleColor: AppColors.card,
    openColor: AppColors.ground,
    closedShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: AppColors.border),
    ),
    openBuilder: (context, _) => BarrageScreen(barrage: reading.barrage),
    closedBuilder: (context, open) => Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr(reading.isMissing ? 'lastTried' : 'readingFrom', {
                    'time': context.lang.stamp(
                      reading.isMissing ? reading.checkedAt : reading.readAt,
                    ),
                  }),
                  style: AppText.sans(14),
                ),
              ),
              const SizedBox(width: 8),
              const SampleButton(),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(child: _WeatherGlance()),
              const SizedBox(width: 12),
              Pressable(
                onTap: open,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 46),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.text,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    context.tr('seeDetails'),
                    style: AppText.sans(
                      15,
                      weight: 600,
                      color: AppColors.ground,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Temperature and sky at this barrage; opens the Weather screen.
class _WeatherGlance extends StatelessWidget {
  const _WeatherGlance();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final now = app.weather?.now;
    return Pressable(
      onTap: () => app.openTab(2),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 46),
        child: Row(
          children: [
            Icon(
              switch (now?.sky) {
                Sky.clear when !now!.isDay => Icons.nightlight_outlined,
                Sky.clear => Icons.wb_sunny_outlined,
                Sky.rain || Sky.storm => Icons.umbrella_outlined,
                _ => Icons.cloud_outlined,
              },
              size: 22,
              color: AppColors.text,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                now == null
                    ? context.tr('navWeather')
                    : '${now.temperature}°  ${context.tr(now.key)}',
                style: AppText.body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
