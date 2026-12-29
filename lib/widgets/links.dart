import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'motion.dart';

final ffdPage = Uri.parse('https://ffd.pmd.gov.pk/rivers/indus');

/// Opens a page or the phone dialler, and says so when the phone cannot.
Future<void> openLink(BuildContext context, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  final problem = context.lang.tr('cannotOpen');
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception {
    opened = false;
  }
  if (!opened) {
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: AppColors.pressed,
        content: Text(problem, style: AppText.body),
      ),
    );
  }
}

class FfdButton extends StatelessWidget {
  const FfdButton({super.key});

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: () => openLink(context, ffdPage),
    child: Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outline),
      ),
      child: Text(context.tr('openFfd'), style: AppText.strong),
    ),
  );
}
