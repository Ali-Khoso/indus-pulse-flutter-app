import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/motion.dart';
import 'alerts_screen.dart';
import 'home_screen.dart';
import 'river_screen.dart';
import 'weather_screen.dart';

/// Bottom menu, and the fade-through between its four screens.
class Shell extends StatelessWidget {
  const Shell({super.key});

  static const _pages = [
    HomeScreen(),
    RiverScreen(),
    WeatherScreen(),
    AlertsScreen(),
  ];

  static const _items = [
    ('navHome', Icons.water_drop_outlined, Icons.water_drop),
    ('navRiver', Icons.route_outlined, Icons.route),
    ('navWeather', Icons.cloud_outlined, Icons.cloud),
    ('navAlerts', Icons.notifications_outlined, Icons.notifications),
  ];

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Scaffold(
      body: !app.isReady
          ? const SizedBox.expand()
          : PageTransitionSwitcher(
              duration: Motion.of(context, Motion.page),
              transitionBuilder: (child, animation, secondary) =>
                  FadeThroughTransition(
                    animation: animation,
                    secondaryAnimation: secondary,
                    fillColor: AppColors.ground,
                    child: child,
                  ),
              child: _pages[app.tab],
            ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.nav,
          border: Border(top: BorderSide(color: AppColors.pressed)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                for (final (i, (key, icon, activeIcon)) in _items.indexed)
                  Expanded(
                    child: _NavItem(
                      label: context.tr(key),
                      icon: i == app.tab ? activeIcon : icon,
                      active: i == app.tab,
                      onTap: () => app.openTab(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.text : AppColors.quiet;
    return Pressable(
      onTap: onTap,
      label: label,
      selected: active,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppText.sans(13, weight: active ? 600 : 400, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
