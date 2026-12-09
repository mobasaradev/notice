import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../controller/notices_controller.dart';
import '../controller/notices_state.dart';
import '../helper/open_notice_link.dart';
import 'notice_card.dart';
import 'swipe_to_toggle.dart';

/// The scrolling list of cards, with pull to refresh and swipe.
class NoticesList extends ConsumerWidget {
  const NoticesList({required this.state, super.key});

  final NoticesState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(noticesControllerProvider.notifier);
    final spacing = context.spacing;
    final visible = state.visible;

    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          spacing.lg,
          spacing.sm,
          spacing.lg,
          spacing.xxl,
        ),
        itemCount: visible.length,
        separatorBuilder: (_, _) => SizedBox(height: spacing.md),
        itemBuilder: (context, index) {
          final notice = visible[index];
          return SwipeToToggle(
            key: ValueKey(notice.id),
            id: notice.id,
            isRead: notice.isRead,
            onToggle: () => controller.toggleRead(notice.id),
            child: NoticeCard(
              notice: notice,
              expanded: state.expandedId == notice.id,
              onTap: () => controller.toggleExpand(notice.id),
              onOpenLink: () => openNoticeLink(context, notice),
            ),
          );
        },
      ),
    );
  }
}
