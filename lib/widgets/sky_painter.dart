import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/weather.dart';
import '../theme/app_theme.dart';
import 'motion.dart';

/// Matte sky for one moment. The Weather screen fades between two of these.
class SkyScene extends StatelessWidget {
  const SkyScene(this.moment, {super.key});

  final HourWeather moment;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Ambient(
      period: const Duration(seconds: 12),
      still: .2,
      builder: (context, time) => RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _SkyPainter(time, moment.sky, moment.isDay),
        ),
      ),
    ),
  );
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.time, this.sky, this.isDay) : super(repaint: time);

  final Animation<double> time;
  final Sky sky;
  final bool isDay;

  Color get _ground => switch (sky) {
    Sky.clear => isDay ? const Color(0xFF2E3233) : const Color(0xFF17191A),
    Sky.cloudy ||
    Sky.fog => isDay ? const Color(0xFF282B2C) : const Color(0xFF1C1F20),
    Sky.rain => const Color(0xFF202526),
    Sky.storm => const Color(0xFF191C1D),
  };

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = _ground);
    // Everything in the sky sits to the right, clear of the temperature.
    final centre = Offset(size.width - 92, size.height * .34);

    if (sky == Sky.clear) {
      isDay ? _sun(canvas, centre) : _moon(canvas, centre);
    } else {
      final drift = math.sin(time.value * 2 * math.pi) * 10;
      _cloud(
        canvas,
        centre + Offset(12 + drift, -16),
        1,
        const Color(0xFF34393A),
      );
      _cloud(
        canvas,
        centre + Offset(-22 - drift, 22),
        .82,
        const Color(0xFF454C4E),
      );
      if (sky == Sky.rain || sky == Sky.storm) _rain(canvas, size, centre);
      if (sky == Sky.storm) _bolt(canvas, centre + const Offset(-16, 58));
      if (sky == Sky.fog) _fog(canvas, size, centre);
    }
    _banks(canvas, size);
  }

  void _sun(Canvas canvas, Offset c) {
    const color = Color(0xFFCFD1D0);
    canvas.drawCircle(c, 30, Paint()..color = color);
    final ray = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      // Twelve equal rays, so a twelfth of a turn loops without a jump.
      final angle = (i + time.value) * math.pi / 6;
      final way = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(c + way * 42, c + way * 52, ray);
    }
  }

  void _moon(Canvas canvas, Offset c) {
    const stars = [
      Offset(-78, -46), Offset(56, 74), Offset(-66, 62), Offset(46, -58),
      Offset(-34, 104), Offset(-108, 12), //
    ];
    for (final (i, star) in stars.indexed) {
      final glow = .65 + .35 * math.sin(2 * math.pi * (time.value * 2 + i / 6));
      canvas.drawCircle(
        c + star,
        i.isEven ? 1.8 : 1.4,
        Paint()..color = const Color(0xFFCFD1D0).withValues(alpha: glow),
      );
    }
    canvas.drawCircle(c, 38, Paint()..color = const Color(0xFFCFD1D0));
    final crater = Paint()..color = const Color(0xFFB7BABA);
    canvas
      ..drawCircle(c + const Offset(-14, -10), 7, crater)
      ..drawCircle(c + const Offset(9, 12), 10, crater);
  }

  void _cloud(Canvas canvas, Offset c, double scale, Color color) {
    final paint = Paint()..color = color;
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..scale(scale)
      ..drawRRect(
        RRect.fromLTRBR(-100, 0, 100, 48, const Radius.circular(24)),
        paint,
      )
      ..drawCircle(const Offset(-20, -10), 52, paint)
      ..drawCircle(const Offset(44, 4), 38, paint)
      ..drawCircle(const Offset(-66, 14), 34, paint)
      ..restore();
  }

  void _rain(Canvas canvas, Size size, Offset c) {
    for (var i = 0; i < 18; i++) {
      final fall = (time.value * (9 + i % 3) + i * .37) % 1;
      final x = c.dx - 104 + (i * 47) % 190 - fall * 26;
      final y = c.dy + 62 + fall * (size.height * .42);
      canvas.drawLine(
        Offset(x, y),
        Offset(x - 6, y + 20),
        Paint()
          ..color = const Color(0xFF9AA5A8)
              .withValues(alpha: math.sin(fall * math.pi) * .9)
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _bolt(Canvas canvas, Offset at) => canvas.drawPath(
    Path()
      ..moveTo(at.dx + 8, at.dy)
      ..lineTo(at.dx - 8, at.dy + 26)
      ..lineTo(at.dx + 2, at.dy + 26)
      ..lineTo(at.dx - 4, at.dy + 48)
      ..lineTo(at.dx + 16, at.dy + 18)
      ..lineTo(at.dx + 5, at.dy + 18)
      ..close(),
    Paint()..color = const Color(0xFFD5D7D6),
  );

  void _fog(Canvas canvas, Size size, Offset c) {
    final paint = Paint()
      ..color = const Color(0xFF6A7376)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final slide = math.sin(2 * math.pi * (time.value + i / 4)) * 12;
      canvas.drawLine(
        Offset(c.dx - 96 + slide, c.dy + 66 + i * 17),
        Offset(c.dx + 62 + slide, c.dy + 66 + i * 17),
        paint,
      );
    }
  }

  /// Two flat river banks along the bottom edge.
  void _banks(Canvas canvas, Size size) {
    for (final (height, color) in const [
      (66.0, Color(0xFF1A1C1D)),
      (36.0, AppColors.ground),
    ]) {
      final path = Path()..moveTo(0, size.height);
      for (double x = 0; x <= size.width + 8; x += 8) {
        path.lineTo(x, size.height - height + math.sin(x / 58 + height) * 6);
      }
      canvas.drawPath(
        path
          ..lineTo(size.width + 8, size.height)
          ..close(),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.sky != sky || old.isDay != isDay;
}
