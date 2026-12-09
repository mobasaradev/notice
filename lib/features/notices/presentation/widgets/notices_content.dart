import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/notice_filter.dart';
import '../controller/notices_controller.dart';
import '../controller/notices_state.dart';
import '../helper/notice_actions.dart';
import 'filter_chips.dart';
import 'notice_card.dart';
import 'state_message_view.dart';
import 'swipe_to_toggle.dart';

class NoticesContent extends ConsumerWidget {
  const NoticesContent({required this.state, super.key});

  final NoticesState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(noticesControllerProvider.notifier);
    final iconColor = Theme.of(context).colorScheme.primary;
    final iconBackground = Theme.of(context).colorScheme.primaryContainer;
    final notices = state.visible;
    final isUnreadFilter = state.filter == NoticeFilter.unread;

    final noNoticesView = StateMessageView(
      icon: Icons.campaign_outlined,
      iconColor: iconColor,
      iconBackground: iconBackground,
      title: context.tr('state.empty.title'),
      message: context.tr('state.empty.body'),
    );

    final noMatchesView = StateMessageView(
      icon: isUnreadFilter ? Icons.done_all : Icons.inbox_outlined,
      iconColor: iconColor,
      iconBackground: iconBackground,
      title: context.tr(
        isUnreadFilter ? 'state.caughtUp.title' : 'state.noCategory.title',
      ),
      message: context.tr(
        isUnreadFilter ? 'state.caughtUp.body' : 'state.noCategory.body',
      ),
    );

    final filterChips = Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FilterChips(
          selected: state.filter,
          onSelected: controller.setFilter,
        ),
      ),
    );

    final noticeList = RefreshIndicator(
      onRefresh: () => refreshNotices(context, controller),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        itemCount: notices.length,
        separatorBuilder: (_, _) => SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          final notice = notices[index];
          return SwipeToToggle(
            key: ValueKey(notice.id),
            id: notice.id,
            isRead: notice.isRead,
            onToggle: () => toggleNoticeWithUndo(context, controller, notice),
            child: NoticeCard(
              notice: notice,
              expanded: state.expandedId == notice.id,
              onTap: () => runWithRetry(
                context,
                () => controller.toggleExpand(notice.id),
                'snack.markReadFailed',
              ),
              onOpenLink: () => openNoticeLink(context, notice),
            ),
          );
        },
      ),
    );

    if (state.items.isEmpty) {
      return _RefreshableView(
        onRefresh: () => refreshNotices(context, controller),
        child: noNoticesView,
      );
    }

    return Column(
      children: [
        filterChips,
        Expanded(
          child: notices.isEmpty
              ? _RefreshableView(
                  onRefresh: () => refreshNotices(context, controller),
                  child: noMatchesView,
                )
              : noticeList,
        ),
      ],
    );
  }
}

class _RefreshableView extends StatelessWidget {
  const _RefreshableView({required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: child,
          ),
        ),
      ),
    );
  }
}
