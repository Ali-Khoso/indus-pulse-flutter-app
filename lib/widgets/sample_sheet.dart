import 'package:material_ui/material_ui.dart';

import '../data/river_repository.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'links.dart';
import 'motion.dart';

/// "Sample data", tappable: says what it means and shows the other states.
class SampleButton extends StatelessWidget {
  const SampleButton({super.key});

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: () => showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => const _SampleSheet(),
    ),
    child: Container(
      constraints: const BoxConstraints(minHeight: 44),
      alignment: AlignmentDirectional.centerEnd,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.tr('sampleData'),
            style: AppText.sans(14, color: AppColors.quiet),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.info_outline, size: 18, color: AppColors.quiet),
        ],
      ),
    ),
  );
}

class _SampleSheet extends StatelessWidget {
  const _SampleSheet();

  static const _keys = {
    SampleMode.current: 'modeCurrent',
    SampleMode.old: 'modeOld',
    SampleMode.missing: 'modeMissing',
  };

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.tr('sampleTitle'),
              style: AppText.serif(24, weight: 400, height: 1.2),
            ),
            const SizedBox(height: 8),
            Text(context.tr('sampleBody'), style: AppText.quiet),
            const SizedBox(height: 18),
            Text(context.tr('sampleTry'), style: AppText.strong),
            const SizedBox(height: 6),
            for (final mode in SampleMode.values)
              Pressable(
                selected: mode == app.sampleMode,
                onTap: () {
                  app.showSample(mode);
                  Navigator.pop(context);
                },
                child: Container(
                  constraints: const BoxConstraints(minHeight: 50),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.tr(_keys[mode]!),
                          style: AppText.body,
                        ),
                      ),
                      if (mode == app.sampleMode)
                        const Icon(Icons.check, color: AppColors.text),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 14),
            const FfdButton(),
          ],
        ),
      ),
    );
  }
}
