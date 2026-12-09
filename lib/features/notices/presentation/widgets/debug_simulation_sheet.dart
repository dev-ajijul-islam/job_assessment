import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/debug/mock_failure_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../controllers/notices_controller.dart';

/// Modal bottom sheet exposing deterministic one-shot failure switches
/// for demonstrating the Error state and Save-failed rollback.
class DebugSimulationSheet extends ConsumerWidget {
  const DebugSimulationSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(mockFailureControllerProvider);
    final failureController = ref.read(mockFailureControllerProvider.notifier);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'debug_menu_title'.tr(),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.md),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('debug_fail_next_load'.tr()),
              value: config.failNextLoadOnce,
              onChanged: failureController.armNextLoadFailure,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('debug_fail_next_save'.tr()),
              value: config.failNextSaveOnce,
              onChanged: failureController.armNextSaveFailure,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  ref.read(noticesControllerProvider.notifier).resetAll();
                },
                icon: const Icon(Icons.restart_alt),
                label: Text('debug_reset_read_state'.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
