import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/helper/notice_time_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/notice.dart';
import '../helper/notice_extensions.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({required this.notice, required this.onTap, super.key});

  final Notice notice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = context.locale.languageCode;
    final isUnread = !notice.isRead;

    final title = notice.title(language);
    final time = formatNoticeTime(context, notice.publishedAt, DateTime.now());
    final category = context.tr('category.${notice.category.name}');
    final subtitle = '$time · $category';

    final categoryTile = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.md),
      ),
      child: Icon(notice.category.icon, color: scheme.onSurfaceVariant),
    );

    final titleAndSubtitle = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: isUnread ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    final newBadge = Text(
      context.tr('badge.new'),
      style: TextStyle(
        color: scheme.primary,
        fontWeight: FontWeight.w800,
        fontSize: 16,
      ),
    );

    return Semantics(
      container: true,
      button: true,
      label:
          '${context.tr(isUnread ? 'a11y.unread' : 'a11y.read')}. $title. $subtitle',
      onTap: onTap,
      child: AnimatedOpacity(
        opacity: isUnread ? 1 : 0.6,
        duration: const Duration(milliseconds: 250),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radius),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  categoryTile,
                  SizedBox(width: AppSpacing.md),
                  Expanded(child: titleAndSubtitle),
                  if (isUnread) ...[SizedBox(width: AppSpacing.sm), newBadge],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
