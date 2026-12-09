import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/app_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../controller/notices_controller.dart';

Future<void> showDebugSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (_) => const DebugSheet(),
);

class DebugSheet extends ConsumerWidget {
  const DebugSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final server = ref.watch(mockServerProvider);
    final controller = ref.read(noticesControllerProvider.notifier);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('debug.title'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              context.tr('debug.hint'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            _DebugSwitch(
              titleKey: 'debug.failNextLoad',
              flag: server.failNextLoad,
              onChanged: (on) {
                if (on) controller.reload();
              },
            ),
            _DebugSwitch(
              titleKey: 'debug.failNextSave',
              flag: server.failNextSave,
            ),
            _DebugSwitch(
              titleKey: 'debug.emptyResponse',
              flag: server.emptyResponse,
              onChanged: (_) => controller.reload(),
            ),
          ],
        ),
      ),
    );
  }
}

class _DebugSwitch extends StatelessWidget {
  const _DebugSwitch({
    required this.titleKey,
    required this.flag,
    this.onChanged,
  });

  final String titleKey;
  final ValueNotifier<bool> flag;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: flag,
      builder: (context, isOn, _) => SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(context.tr(titleKey)),
        value: isOn,
        onChanged: (on) {
          flag.value = on;
          onChanged?.call(on);
          Navigator.pop(context);
        },
      ),
    );
  }
}
