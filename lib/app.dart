import 'package:material_ui/material_ui.dart';

import 'screens/shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

class IndusPulseApp extends StatelessWidget {
  const IndusPulseApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) => AppScope(
    state: state,
    child: MaterialApp(
      title: 'Indus Pulse',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      builder: (context, child) => Directionality(
        textDirection: context.lang.rtl ? TextDirection.rtl : TextDirection.ltr,
        // Larger text is respected up to the size the layouts were tested at.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.4,
          child: child!,
        ),
      ),
      home: const Shell(),
    ),
  );
}
