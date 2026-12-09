import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/helper/notice_time_formatter.dart';
import '../../../core/theme/app_theme.dart';
import 'controller/notices_controller.dart';
import 'helper/notice_actions.dart';
import 'widgets/debug_sheet.dart';
import 'widgets/notices_content.dart';
import 'widgets/notices_skeleton.dart';
import 'widgets/state_message_view.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(noticesControllerProvider);
    final controller = ref.read(noticesControllerProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    final notices = async.value;
    final unreadCount = notices?.unreadCount ?? 0;
    final unreadText = formatCount(context, unreadCount);
    final hasNotices = notices != null && notices.items.isNotEmpty;

    final unreadBadge = Semantics(
      label: context.tr('notices.unreadCount', args: [unreadText]),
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
            unreadText,
            style: TextStyle(
              color: scheme.onPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );

    final markAllReadButton = TextButton(
      onPressed: unreadCount > 0
          ? () => runWithRetry(
              context,
              controller.markAllRead,
              'snack.markAllFailed',
            )
          : null,
      child: Text(context.tr('notices.markAllRead')),
    );

    final isBangla = context.locale.languageCode == 'bn';
    final menuItems = [
      ('language', Icons.translate, context.tr('menu.languageName')),
      ('debug', Icons.bug_report_outlined, context.tr('menu.debug')),
    ];
    final moreMenu = PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      position: PopupMenuPosition.under,
      onSelected: (value) => value == 'language'
          ? context.setLocale(Locale(isBangla ? 'en' : 'bn'))
          : showDebugSheet(context),
      itemBuilder: (context) => [
        for (final (value, icon, title) in menuItems)
          PopupMenuItem(
            value: value,
            child: ListTile(
              leading: Icon(icon),
              title: Text(title),
              contentPadding: EdgeInsets.zero,
            ),
          ),
      ],
    );

    final errorView = StateMessageView(
      icon: Icons.warning_amber_rounded,
      iconColor: scheme.error,
      iconBackground: scheme.errorContainer,
      title: context.tr('state.error.title'),
      message: context.tr('state.error.body'),
      action: FilledButton(
        onPressed: controller.reload,
        child: Text(context.tr('state.retry')),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Row(
          children: [
            Flexible(child: Text(context.tr('notices.title'))),
            if (unreadCount > 0) ...[
              SizedBox(width: AppSpacing.sm),
              unreadBadge,
            ],
          ],
        ),
        actions: [
          if (hasNotices) markAllReadButton,
          moreMenu,
          SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
            child: async.when(
              skipLoadingOnRefresh: false,
              loading: () => const NoticesSkeleton(),
              error: (_, _) => errorView,
              data: (state) => NoticesContent(state: state),
            ),
          ),
        ),
      ),
    );
  }
}
