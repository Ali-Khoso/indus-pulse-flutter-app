import 'package:material_ui/material_ui.dart';

import '../data/barrage.dart';
import '../theme/app_theme.dart';

/// Seven days of flow. [progress] from 0 to 1 draws the line.
class FlowChartPainter extends CustomPainter {
  const FlowChartPainter({
    required this.reading,
    required this.progress,
    required this.limitLabels,
    required this.textScaler,
  });

  final Reading reading;
  final double progress;
  final List<String> limitLabels;
  final TextScaler textScaler;

  TextPainter _text(String value) => TextPainter(
    text: TextSpan(
      text: value,
      style: AppText.sans(12, color: AppColors.quiet),
    ),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final history = reading.history;
    final limits = reading.barrage.limits.take(3).toList();
    final labels = [for (final l in limitLabels) _text(l)];
    final labelWidth = labels.fold<double>(
      0,
      (w, l) => l.width > w ? l.width : w,
    );
    final right = size.width - labelWidth - 14;
    final bottom = size.height - 26;

    final highest = [...history, limits.last].reduce((a, b) => a > b ? a : b);
    double yOf(double v) => bottom - v / highest * (bottom - 10);
    double xOf(int i) => 10 + i * (right - 16) / (history.length - 1);

    final grid = Paint()
      ..color = const Color(0xFF4A4A4D)
      ..strokeWidth = 1;
    for (final (i, limit) in limits.indexed) {
      final y = yOf(limit);
      for (double x = 4; x < right; x += 8) {
        canvas.drawLine(Offset(x, y), Offset(x + 3, y), grid);
      }
      labels[i].paint(canvas, Offset(right + 10, y - labels[i].height / 2));
    }

    for (var i = 0; i < history.length; i++) {
      final day = reading.readAt
          .subtract(Duration(days: history.length - 1 - i))
          .day;
      final label = _text('$day');
      label.paint(
        canvas,
        Offset(xOf(i) - label.width / 2, size.height - label.height),
      );
    }

    final line = Path()..moveTo(xOf(0), yOf(history[0]));
    for (var i = 1; i < history.length; i++) {
      line.lineTo(xOf(i), yOf(history[i]));
    }
    final metric = line.computeMetrics().first;
    final end = metric.length * progress;
    canvas.drawPath(
      metric.extractPath(0, end),
      Paint()
        ..color = reading.level.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final tip = metric.getTangentForOffset(end)?.position;
    if (tip != null) {
      canvas
        ..drawCircle(tip, 7.5, Paint()..color = AppColors.card)
        ..drawCircle(tip, 5, Paint()..color = reading.level.color);
    }
  }

  @override
  bool shouldRepaint(FlowChartPainter old) =>
      old.progress != progress ||
      old.reading != reading ||
      old.textScaler != textScaler;
}
