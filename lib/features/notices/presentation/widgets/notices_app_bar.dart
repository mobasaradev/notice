import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../controller/notices_controller.dart';
import 'more_menu.dart';
import 'unread_count_badge.dart';

class NoticesAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const NoticesAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(noticesControllerProvider).value;
    final controller = ref.read(noticesControllerProvider.notifier);
    final spacing = context.spacing;
    final unread = data?.unreadCount ?? 0;
    final hasNotices = data != null && data.items.isNotEmpty;

    return AppBar(
      titleSpacing: spacing.lg,
      title: Row(
        children: [
          Flexible(child: Text(context.tr('notices.title'))),
          if (unread > 0) ...[
            SizedBox(width: spacing.sm),
            UnreadCountBadge(count: unread),
          ],
        ],
      ),
      actions: [
        if (hasNotices)
          TextButton(
            onPressed: unread > 0 && !data.isMarkingAll
                ? controller.markAllRead
                : null,
            child: Text(context.tr('notices.markAllRead')),
          ),
        const MoreMenu(),
        SizedBox(width: spacing.xs),
      ],
    );
  }
}
