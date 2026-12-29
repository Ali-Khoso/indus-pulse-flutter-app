import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Draws the winding Indus, moving streaks of current and three barrages.
class RiverPainter extends CustomPainter {
  RiverPainter(this.time, this.stations) : super(repaint: time);

  final Animation<double> time;

  /// Status colour of each barrage, north to south.
  final List<Color> stations;

  /// Size of the drawing before it is scaled to the phone.
  static const width = 390.0;
  static const height = 1000.0;

  static const _places = [Offset(112, 94), Offset(262, 300), Offset(130, 506)];

  static final _river = Path()
    ..moveTo(210, -10)
    ..cubicTo(210, 36, 112, 44, 112, 94)
    ..cubicTo(112, 178, 262, 206, 262, 300)
    ..cubicTo(262, 392, 130, 414, 130, 506)
    ..cubicTo(130, 640, 236, 700, 206, 880);

  static final PathMetric _line = _river.computeMetrics().first;

  /// Dashes of [length] every [gap], shifted downstream by [time]. The shift
  /// covers [laps] whole gaps per loop so the movement never jumps.
  void _current(
    Canvas canvas,
    double side,
    double length,
    double gap,
    int laps,
    Color color,
  ) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final shift = time.value * gap * laps % gap;
    canvas
      ..save()
      ..translate(side, 0);
    for (var from = shift - gap; from < _line.length; from += gap) {
      canvas.drawPath(
        _line.extractPath(math.max(0, from), math.max(0, from + length)),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..scale(size.width / width);

    final water = Paint()..color = AppColors.waterBack;
    final sea = Path()..moveTo(0, 858);
    for (double x = 0; x <= width; x += 6) {
      final angle = 2 * math.pi * (x / width * 2 + time.value);
      sea.lineTo(x, 850 + math.sin(angle) * 5);
    }
    sea
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();
    canvas
      ..drawPath(sea, water)
      ..drawPath(
        _river,
        Paint()
          ..color = AppColors.waterBack
          ..style = PaintingStyle.stroke
          ..strokeWidth = 46,
      );
    _current(canvas, -9, 26, 120, 3, const Color(0xFF596366));
    _current(canvas, 8, 44, 120, 4, AppColors.waterLine);

    final gate = Paint()
      ..color = AppColors.text
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (final (i, place) in _places.indexed) {
      canvas
        ..drawCircle(place, 30, Paint()..color = AppColors.ground)
        ..drawCircle(
          place,
          22,
          Paint()
            ..color = stations[i]
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      for (final dy in const [-5.0, 5.0]) {
        canvas.drawLine(place + Offset(-10, dy), place + Offset(10, dy), gate);
      }
    }
  }

  @override
  bool shouldRepaint(RiverPainter old) => old.stations != stations;
}
