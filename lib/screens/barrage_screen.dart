import 'package:material_ui/material_ui.dart';

import '../data/barrage.dart';
import '../data/flood_level.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/flow_chart.dart';
import '../widgets/links.dart';
import '../widgets/motion.dart';

class BarrageScreen extends StatelessWidget {
  const BarrageScreen({super.key, required this.barrage});

  final Barrage barrage;

  @override
  Widget build(BuildContext context) {
    final reading = context.app.readingOf(barrage);
    final name = context.tr(barrage.id);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                tooltip: context.tr('back'),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: const Icon(Icons.arrow_back, color: AppColors.text),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 16),
              child: _Summary(reading),
            ),
            if (!reading.isMissing) ...[
              _ChartCard(reading),
              const SizedBox(height: 18),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      context.tr('limitsTitle', {'name': name}),
                      style: AppText.strong,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final (i, stage) in FloodLevel.stages.indexed)
                    _LimitRow(stage, barrage.limits[i], _mark(reading, stage)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const FfdButton(),
          ],
        ),
      ),
    );
  }

  /// Where the reading stands against one stage.
  String? _mark(Reading reading, FloodLevel stage) {
    if (reading.isMissing) return null;
    if (stage == reading.level) return 'nowHere';
    if (stage.index < reading.level.index) return 'passed';
    return stage.index == reading.level.index + 1 ? 'nextLevel' : null;
  }
}

class _Summary extends StatelessWidget {
  const _Summary(this.reading);

  final Reading reading;

  @override
  Widget build(BuildContext context) {
    final missing = reading.isMissing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('barrage', {'name': context.tr(reading.barrage.id)}),
          style: AppText.sans(17, weight: 500),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 20,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            Text(
              missing ? '– –' : reading.lakh!.toStringAsFixed(2),
              style: AppText.serif(88),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusLabel(reading.level),
                const SizedBox(height: 2),
                Text(
                  missing
                      ? context.tr('noNumber')
                      : context.tr('cusecs', {
                          'full': fullCusecs(reading.lakh!),
                        }),
                  style: AppText.quiet,
                ),
                const SizedBox(height: 10),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${context.tr(missing ? 'lastTried' : 'readingFrom', {'time': context.lang.stamp(missing ? reading.checkedAt : reading.readAt)})}  ·  ${context.tr('sampleData')}',
          style: AppText.small,
        ),
        if (missing || reading.isOld)
          Text(
            missing
                ? context.tr('notSafe')
                : context.tr('oldReading', {'days': reading.daysOld}),
            style: AppText.body,
          ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard(this.reading);

  final Reading reading;

  @override
  Widget build(BuildContext context) {
    final history = reading.history;
    final change = history.last - history.first;
    final value = change.abs().toStringAsFixed(2);
    return MatteCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            change.abs() < 0.03
                ? context.tr('changeNone')
                : context.tr(change > 0 ? 'changeUp' : 'changeDown', {
                    'value': value,
                  }),
            style: AppText.strong,
          ),
          const SizedBox(height: 10),
          Semantics(
            label: context.tr('chartLabel', {
              'from': history.first.toStringAsFixed(2),
              'to': history.last.toStringAsFixed(2),
            }),
            excludeSemantics: true,
            child: SizedBox(
              height: 172,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Motion.of(context, Motion.chart),
                // Waits for the card to finish opening, then draws.
                curve: const Interval(.2, 1, curve: Curves.easeOutCubic),
                builder: (context, progress, _) => CustomPaint(
                  painter: FlowChartPainter(
                    reading: reading,
                    progress: progress,
                    limitLabels: [
                      for (var i = 0; i < 3; i++)
                        '${context.tr('tick$i')} '
                            '${shortNumber(reading.barrage.limits[i])}',
                    ],
                    textScaler: MediaQuery.textScalerOf(context),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr('chartNote', {
              'month': context.tr('month${reading.readAt.month}'),
            }),
            style: AppText.small,
          ),
        ],
      ),
    );
  }
}

class _LimitRow extends StatelessWidget {
  const _LimitRow(this.stage, this.limit, this.mark);

  final FloodLevel stage;
  final double limit;
  final String? mark;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 40),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: AppColors.pressed)),
    ),
    child: Row(
      children: [
        Expanded(flex: 5, child: StatusLabel(stage)),
        Expanded(
          flex: 2,
          child: Text(
            context.tr('lakhValue', {'value': shortNumber(limit)}),
            style: AppText.body,
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            mark == null ? '' : context.tr(mark!),
            textAlign: TextAlign.end,
            style: AppText.quiet,
          ),
        ),
      ],
    ),
  );
}
