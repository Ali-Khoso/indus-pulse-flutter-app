import 'package:material_ui/material_ui.dart';

import '../data/barrage.dart';
import '../data/flood_level.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/links.dart';
import '../widgets/motion.dart';
import 'barrage_screen.dart';

/// Only repeats which official limit a reading has passed. It never predicts.
class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  /// Name key, description key and number. Checked on 30 December 2026 at
  /// pdma.gos.pk (1122 and 1736) and edhi.org (115).
  static const _contacts = [
    ('rescue', 'rescueInfo', '1122'),
    ('pdma', 'pdmaInfo', '1736'),
    ('edhi', 'edhiInfo', '115'),
  ];

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final readings = [for (final b in Barrage.all) app.readingOf(b)];
    final passed = [
      for (final r in readings)
        if (r.level.index >= FloodLevel.low.index) r,
    ]..sort((a, b) => b.level.index.compareTo(a.level.index));
    final missing = [
      for (final r in readings)
        if (r.isMissing) context.tr(r.barrage.id),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
            child: ScreenTitle(
              context.tr('navAlerts'),
              context.tr('alertsIntro'),
            ),
          ),
          if (missing.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MatteCard(
                child: Text(
                  context.tr('alertsMissing', {'names': missing.join(', ')}),
                  style: AppText.body,
                ),
              ),
            )
          else if (passed.isEmpty)
            MatteCard(child: Text(context.tr('noAlerts'), style: AppText.body)),
          for (final (i, reading) in passed.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: i == 0 ? _MainAlert(reading) : _SmallAlert(reading),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 14, 8, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(context.tr('callHelp'), style: AppText.strong),
                ),
                const SizedBox(height: 8),
                for (final (name, info, number) in _contacts)
                  _Contact(context.tr(name), context.tr(info), number),
                const SizedBox(height: 14),
                Text(context.tr('notOfficial'), style: AppText.small),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _open(BuildContext context, Reading reading) => Navigator.of(context).push(
  PageRouteBuilder<void>(
    transitionDuration: Motion.of(context, Motion.open),
    reverseTransitionDuration: Motion.of(context, Motion.page),
    pageBuilder: (_, _, _) => BarrageScreen(barrage: reading.barrage),
    transitionsBuilder: (_, animation, _, child) => FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, .06),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Motion.curve)),
        child: child,
      ),
    ),
  ),
);

class _MainAlert extends StatelessWidget {
  const _MainAlert(this.reading);

  final Reading reading;

  @override
  Widget build(BuildContext context) {
    final color = reading.level.color;
    final limit =
        reading.barrage.limits[FloodLevel.stages.indexOf(reading.level)];
    return MatteCard(
      color: Color.lerp(AppColors.card, color, .07)!,
      border: Color.lerp(AppColors.border, color, .35)!,
      radius: 22,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Pulse(color),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  context.tr('alertAt', {
                    'level': context.tr(reading.level.key),
                    'name': context.tr(reading.barrage.id),
                  }),
                  style: AppText.serif(26, weight: 400, height: 1.2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            context.tr('alertBody', {'limit': shortNumber(limit)}),
            style: AppText.body,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('sampleWarning', {
                    'time': context.lang.stamp(reading.readAt),
                  }),
                  style: AppText.small,
                ),
              ),
              Pressable(
                onTap: () => _open(context, reading),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  alignment: Alignment.center,
                  child: Text(
                    context.tr('seeRiver'),
                    style: AppText.strong.copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.quiet,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmallAlert extends StatelessWidget {
  const _SmallAlert(this.reading);

  final Reading reading;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: () => _open(context, reading),
    child: MatteCard(
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusLabel(
            reading.level,
            text: context.tr('alertAt', {
              'level': context.tr(reading.level.key),
              'name': context.tr(reading.barrage.id),
            }),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr('sampleWarning', {
              'time': context.lang.stamp(reading.readAt),
            }),
            style: AppText.small,
          ),
        ],
      ),
    ),
  );
}

/// One calm ring every three seconds.
class _Pulse extends StatelessWidget {
  const _Pulse(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: 28,
      child: Ambient(
        period: const Duration(seconds: 3),
        builder: (context, time) =>
            CustomPaint(painter: _PulsePainter(time, color)),
      ),
    ),
  );
}

class _PulsePainter extends CustomPainter {
  _PulsePainter(this.time, this.color) : super(repaint: time);

  final Animation<double> time;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final grow = Curves.easeOut.transform((time.value / .7).clamp(0, 1));
    canvas
      ..drawCircle(
        centre,
        8 + grow * 8,
        Paint()
          ..color = color.withValues(alpha: (1 - grow) * .7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      )
      ..drawCircle(centre, 8, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PulsePainter old) => old.color != color;
}

class _Contact extends StatelessWidget {
  const _Contact(this.name, this.info, this.number);

  final String name;
  final String info;
  final String number;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 62),
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: AppColors.pressed)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: AppText.sans(15, weight: 500)),
              Text(info, style: AppText.small),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Pressable(
          label: context.tr('call', {'name': name, 'number': number}),
          onTap: () => openLink(context, Uri(scheme: 'tel', path: number)),
          child: Container(
            width: 92,
            constraints: const BoxConstraints(minHeight: 46),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.pressed,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF4A4A4D)),
            ),
            child: Text(number, style: AppText.strong),
          ),
        ),
      ],
    ),
  );
}
