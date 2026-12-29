import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

import '../data/barrage.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import '../widgets/river_painter.dart';
import 'barrage_screen.dart';

/// Scroll down the Indus from Guddu to the sea.
class RiverScreen extends StatelessWidget {
  const RiverScreen({super.key});

  /// Card positions on the 390-wide drawing: (left, top).
  static const _cards = [(172.0, 36.0), (24.0, 240.0), (180.0, 446.0)];

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final readings = [for (final b in Barrage.all) app.readingOf(b)];
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
            child: ScreenTitle(
              context.tr('riverTitle'),
              context.tr('riverIntro'),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                LayoutBuilder(
                  builder: (context, box) {
                    final scale = box.maxWidth / RiverPainter.width;
                    return SingleChildScrollView(
                      child: SizedBox(
                        height: RiverPainter.height * scale,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: ExcludeSemantics(
                                child: Ambient(
                                  period: const Duration(seconds: 6),
                                  builder: (context, time) => CustomPaint(
                                    painter: RiverPainter(time, [
                                      for (final r in readings) r.level.color,
                                    ]),
                                  ),
                                ),
                              ),
                            ),
                            // The river's bends are geography, so the cards
                            // keep their side in right-to-left languages.
                            for (final (i, reading) in readings.indexed)
                              Positioned(
                                left: _cards[i].$1 * scale,
                                top: _cards[i].$2 * scale,
                                width: 194 * scale,
                                child: _StationCard(reading),
                              ),
                            Positioned(
                              left: 24,
                              right: 24,
                              top: 872 * scale,
                              child: Text(
                                context.tr('sea'),
                                style: AppText.serif(24, weight: 400),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 12,
                  child: MatteCard(
                    radius: 14,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.tr('readingsFrom', {
                              'time': context.lang.stamp(readings.first.readAt),
                            }),
                            style: AppText.sans(13),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(context.tr('sampleData'), style: AppText.small),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Grows into the barrage's own screen when tapped.
class _StationCard extends StatelessWidget {
  const _StationCard(this.reading);

  final Reading reading;

  @override
  Widget build(BuildContext context) => OpenContainer(
    transitionDuration: Motion.of(context, Motion.open),
    closedElevation: 0,
    openElevation: 0,
    closedColor: AppColors.card,
    middleColor: AppColors.card,
    openColor: AppColors.ground,
    closedShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: AppColors.border),
    ),
    openBuilder: (context, _) => BarrageScreen(barrage: reading.barrage),
    closedBuilder: (context, _) => Semantics(
      button: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('barrage', {'name': context.tr(reading.barrage.id)}),
              style: AppText.sans(15, weight: 500),
            ),
            const SizedBox(height: 2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  reading.isMissing ? '–' : reading.lakh!.toStringAsFixed(2),
                  style: AppText.serif(38),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    context.tr('lakhCusecs'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.small,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            StatusLabel(reading.level),
            Text(context.tr(reading.trend.name), style: AppText.small),
          ],
        ),
      ),
    ),
  );
}
