import 'package:material_ui/material_ui.dart';

import 'theme/app_theme.dart';

void main() => runApp(
  MaterialApp(
    title: 'Indus Pulse',
    theme: buildTheme(),
    home: Scaffold(
      body: Center(child: Text('Indus Pulse', style: AppText.serif(44))),
    ),
  ),
);
