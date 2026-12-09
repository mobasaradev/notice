import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/notice.dart';
import '../domain/notice_filter.dart';
import 'notice_event.dart';
import 'notice_time_formatter.dart';
import 'notices_controller.dart';
import 'notices_state.dart';
import 'widgets/debug_sheet.dart';
import 'widgets/filter_chips.dart';
import 'widgets/notice_card.dart';
import 'widgets/notices_skeleton.dart';
import 'widgets/state_message_view.dart';
import 'widgets/swipe_to_toggle.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(noticesControllerProvider);
    final controller = ref.read(noticesControllerProvider.notifier);

    // Snackbars are one-shot events from the controller.
    ref.listen(noticesControllerProvider.select((a) => a.value?.event), (
      _,
      event,
    ) {
      if (event == null) return;
      controller.consumeEvent();
      _showEventSnackBar(context, controller, event);
    });

    final data = async.value;
    final hasNotices = data != null && data.items.isNotEmpty;
    final spacing = context.spacing;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: spacing.lg,
        title: Row(
          children: [
            Flexible(child: Text(context.tr('notices.title'))),
            if (data != null && data.unreadCount > 0) ...[
              SizedBox(width: spacing.sm),
              _UnreadCountBadge(count: data.unreadCount),
            ],
          ],
        ),
        actions: [
          if (hasNotices)
            TextButton(
              onPressed: data.unreadCount > 0 && !data.isMarkingAll
                  ? controller.markAllRead
                  : null,
              child: Text(context.tr('notices.markAllRead')),
            ),
          _MoreMenu(),
          SizedBox(width: spacing.xs),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: spacing.maxContentWidth),
            child: async.when(
              skipLoadingOnRefresh: false,
              loading: () => const NoticesSkeleton(),
              error: (_, _) => StateMessageView(
                icon: Icons.warning_amber_rounded,
                iconColor: context.appColors.onDangerSoft,
                iconBackground: context.appColors.dangerSoft,
                title: context.tr('state.error.title'),
                message: context.tr('state.error.body'),
                action: FilledButton(
                  onPressed: controller.reload,
                  child: Text(context.tr('state.retry')),
                ),
              ),
              data: (state) => _Loaded(state: state),
            ),
          ),
        ),
      ),
    );
  }

  void _showEventSnackBar(
    BuildContext context,
    NoticesController controller,
    NoticeEvent event,
  ) {
    final messenger = ScaffoldMessenger.of(context);

    SnackBar bar(String message, {String? actionLabel, VoidCallback? action}) =>
        SnackBar(
          content: Text(message),
          action: actionLabel == null
              ? null
              : SnackBarAction(label: actionLabel, onPressed: action!),
        );

    final snackBar = switch (event) {
      MarkReadFailed(:final id) => bar(
        context.tr('snack.markReadFailed'),
        actionLabel: context.tr('snack.retry').toUpperCase(),
        action: () => controller.markRead(id),
      ),
      MarkUnreadFailed(:final id) => bar(
        context.tr('snack.markUnreadFailed'),
        actionLabel: context.tr('snack.retry').toUpperCase(),
        action: () => controller.markUnread(id),
      ),
      MarkAllFailed() => bar(
        context.tr('snack.markAllFailed'),
        actionLabel: context.tr('snack.retry').toUpperCase(),
        action: controller.markAllRead,
      ),
      RefreshFailed() => bar(context.tr('snack.refreshFailed')),
      ReadToggled(:final id, :final isRead) => bar(
        context.tr(isRead ? 'snack.markedRead' : 'snack.markedUnread'),
        actionLabel: context.tr('snack.undo').toUpperCase(),
        action: () =>
            isRead ? controller.markUnread(id) : controller.markRead(id),
      ),
    };

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }
}

class _UnreadCountBadge extends StatelessWidget {
  const _UnreadCountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: context.tr(
        'notices.unreadCount',
        args: [formatCount(context, count)],
      ),
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(minWidth: 28),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(999),
          ),
          alignment: Alignment.center,
          child: Text(
            formatCount(context, count),
            style: TextStyle(
              color: scheme.onPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _MoreMenu extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBangla = context.locale.languageCode == 'bn';
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      onSelected: (value) {
        if (value == 'language') {
          context.setLocale(Locale(isBangla ? 'en' : 'bn'));
        } else {
          showDebugSheet(context);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'language',
          child: ListTile(
            leading: const Icon(Icons.translate),
            title: Text(context.tr('menu.languageName')),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: 'debug',
          child: ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: Text(context.tr('menu.debug')),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}

class _Loaded extends ConsumerWidget {
  const _Loaded({required this.state});

  final NoticesState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(noticesControllerProvider.notifier);
    final spacing = context.spacing;
    final scheme = Theme.of(context).colorScheme;
    final visible = state.visible;

    // Nothing at all from the server: the empty state from the wireframe.
    if (state.items.isEmpty) {
      return _Refreshable(
        onRefresh: controller.refresh,
        child: StateMessageView(
          icon: Icons.campaign_outlined,
          iconColor: scheme.primary,
          iconBackground: context.appColors.tile,
          title: context.tr('state.empty.title'),
          message: context.tr('state.empty.body'),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            spacing.lg,
            spacing.xs,
            spacing.lg,
            spacing.sm,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilterChips(
              selected: state.filter,
              onSelected: controller.setFilter,
            ),
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? _Refreshable(
                  onRefresh: controller.refresh,
                  child: _noResults(context, state.filter),
                )
              : RefreshIndicator(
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
                          onOpenLink: () => _openLink(context, notice),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _noResults(BuildContext context, NoticeFilter filter) {
    final scheme = Theme.of(context).colorScheme;
    if (filter == NoticeFilter.unread) {
      return StateMessageView(
        icon: Icons.done_all,
        iconColor: scheme.primary,
        iconBackground: context.appColors.tile,
        title: context.tr('state.caughtUp.title'),
        message: context.tr('state.caughtUp.body'),
      );
    }
    return StateMessageView(
      icon: Icons.inbox_outlined,
      iconColor: scheme.primary,
      iconBackground: context.appColors.tile,
      title: context.tr('state.noCategory.title'),
      message: context.tr('state.noCategory.body'),
    );
  }

  Future<void> _openLink(BuildContext context, Notice notice) async {
    final link = notice.link;
    if (link == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final message = context.tr('attachment.openFailed');
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(link),
        mode: LaunchMode.externalApplication,
      );
    } on Object {
      opened = false;
    }
    if (!opened) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

/// Lets a short, non-scrolling view still support pull to refresh.
class _Refreshable extends StatelessWidget {
  const _Refreshable({required this.onRefresh, required this.child});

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
