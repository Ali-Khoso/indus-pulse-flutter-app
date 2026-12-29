import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'motion.dart';

/// Two slow waves with their surface at [level], and a status-coloured line.
class Water extends StatelessWidget {
  const Water({super.key, required this.level, required this.line});

  final double level;
  final Color line;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Ambient(
      period: const Duration(seconds: 12),
      builder: (context, time) => RepaintBoundary(
        child: CustomPaint(painter: _WaterPainter(time, level, line)),
      ),
    ),
  );
}

class _WaterPainter extends CustomPainter {
  _WaterPainter(this.time, this.level, this.line) : super(repaint: time);

  final Animation<double> time;
  final double level;
  final Color line;

  /// The surface across the full width. [laps] is a whole number, so the last
  /// frame of a loop meets the first without a jump.
  Path _surface(Size size, double y, double waves, double height, int laps) {
    final path = Path();
    for (double x = 0; x <= size.width + 6; x += 6) {
      final angle = 2 * math.pi * (x / size.width * waves + time.value * laps);
      final point = y + math.sin(angle) * height;
      x == 0 ? path.moveTo(x, point) : path.lineTo(x, point);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    Path fill(Path surface) => Path.from(surface)
      ..lineTo(size.width + 6, size.height)
      ..lineTo(0, size.height)
      ..close();

    final back = _surface(size, level - 8, 2, 6, -1);
    final front = _surface(size, level, 1, 7, 1);
    canvas
      ..drawPath(fill(back), Paint()..color = AppColors.waterBack)
      ..drawPath(fill(front), Paint()..color = AppColors.water)
      ..drawPath(
        front,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_WaterPainter old) =>
      old.level != level || old.line != line;
}
