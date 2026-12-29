import 'package:material_ui/material_ui.dart';

import '../data/flood_level.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

/// A flood colour is never shown without its word.
class StatusLabel extends StatelessWidget {
  const StatusLabel(this.level, {super.key, this.size = 15, this.text});

  final FloodLevel level;
  final double size;
  final String? text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: size * .75,
        height: size * .75,
        decoration: BoxDecoration(
          color: level.color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          text ?? context.tr(level.key),
          style: AppText.sans(size, weight: 600),
        ),
      ),
    ],
  );
}

/// Flat card with a hairline border: no gloss, glow or gradient.
class MatteCard extends StatelessWidget {
  const MatteCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = AppColors.card,
    this.border = AppColors.border,
    this.radius = 20,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color border;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border),
    ),
    child: child,
  );
}

/// Title and intro line at the top of a screen.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, this.intro, {super.key});

  final String title;
  final String intro;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(title, style: AppText.serif(28, weight: 400, height: 1.15)),
      ),
      const SizedBox(height: 4),
      Text(intro, style: AppText.quiet),
    ],
  );
}

/// 287,500 for 2.875 lakh.
String fullCusecs(double lakh) => (lakh * 100000)
    .round()
    .toString()
    .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');

/// 3.5, but 5 rather than 5.0.
String shortNumber(double v) => v == v.roundToDouble() ? '${v.round()}' : '$v';
