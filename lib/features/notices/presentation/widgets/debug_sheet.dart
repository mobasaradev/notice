import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/app_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../controller/notices_controller.dart';

Future<void> showDebugSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (_) => const DebugSheet(),
);

/// The small debug switch from the brief.
///
/// Switches that change what a *load* returns reload the list straight away,
/// so the screen behind reacts in real time without a manual refresh.
class DebugSheet extends ConsumerWidget {
  const DebugSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flags = ref.watch(debugFlagsProvider);
    final controller = ref.read(noticesControllerProvider.notifier);
    final spacing = context.spacing;

    return SafeArea(
      child: ListenableBuilder(
        listenable: flags,
        builder: (context, _) => Padding(
          padding: EdgeInsets.fromLTRB(spacing.lg, 0, spacing.lg, spacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('debug.title'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: spacing.xs),
              Text(
                context.tr('debug.hint'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('debug.failNextLoad')),
                value: flags.failNextLoad,
                onChanged: (on) {
                  flags.failNextLoad = on;
                  if (on) controller.reload();
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('debug.failNextSave')),
                value: flags.failNextSave,
                onChanged: (on) => flags.failNextSave = on,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('debug.emptyResponse')),
                value: flags.emptyResponse,
                onChanged: (on) {
                  flags.emptyResponse = on;
                  controller.reload();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
