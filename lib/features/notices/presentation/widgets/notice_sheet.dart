import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/helper/notice_time_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/notice.dart';
import '../controller/notices_controller.dart';
import '../helper/notice_actions.dart';

Future<void> openNotice(
  BuildContext context,
  NoticesController controller,
  Notice notice,
) {
  if (!notice.isRead) {
    setNoticeRead(context, controller, notice.id, isRead: true);
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
    builder: (_) => NoticeSheet(notice: notice),
  );
}

class NoticeSheet extends StatelessWidget {
  const NoticeSheet({required this.notice, super.key});

  final Notice notice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final language = context.locale.languageCode;
    final time = formatNoticeTime(context, notice.publishedAt, DateTime.now());
    final category = context.tr('category.${notice.category.name}');

    final scheme = theme.colorScheme;

    return SafeArea(
      bottom: false,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 0),
            child: Material(
              color: scheme.surface,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notice.title(language),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Text(
                        '$time · $category',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: AppSpacing.lg),
                      Text(
                        notice.body(language),
                        style: theme.textTheme.bodyLarge,
                      ),
                      if (notice.link != null) ...[
                        SizedBox(height: AppSpacing.lg),
                        ActionChip(
                          avatar: const Icon(Icons.attach_file, size: 18),
                          label: Text(context.tr('attachment.label')),
                          onPressed: () => openNoticeLink(context, notice),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: -20,
            right: 9,
            child: IconButton.filled(
              tooltip: context.tr('a11y.close'),
              icon: const Icon(Icons.close),
              style: IconButton.styleFrom(
                shape: const CircleBorder(),
                backgroundColor: scheme.surfaceContainerHighest,
                foregroundColor: scheme.onSurface,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}
