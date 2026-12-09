import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/helper/notice_time_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/notice.dart';
import '../helper/notice_extensions.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.expanded,
    required this.onTap,
    required this.onOpenLink,
    super.key,
  });

  final Notice notice;
  final bool expanded;
  final VoidCallback onTap;
  final VoidCallback onOpenLink;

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
      child: Icon(notice.category.icon, color: scheme.primary),
    );

    final titleAndSubtitle = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: expanded ? null : 2,
          overflow: expanded ? TextOverflow.visible : TextOverflow.ellipsis,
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

    final newBadge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: scheme.primary),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: scheme.primary),
          const SizedBox(width: 6),
          Text(
            context.tr('badge.new'),
            style: TextStyle(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );

    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        categoryTile,
        SizedBox(width: AppSpacing.md),
        Expanded(child: titleAndSubtitle),
        if (isUnread) ...[SizedBox(width: AppSpacing.sm), newBadge],
      ],
    );

    final attachmentChip = ActionChip(
      avatar: const Icon(Icons.attach_file, size: 18),
      label: Text(context.tr('attachment.label')),
      onPressed: onOpenLink,
    );

    final fullText = Padding(
      padding: EdgeInsets.only(top: AppSpacing.md),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notice.body(language), style: theme.textTheme.bodyLarge),
            if (notice.link != null) ...[
              SizedBox(height: AppSpacing.md),
              attachmentChip,
            ],
          ],
        ),
      ),
    );

    return Semantics(
      container: true,
      button: true,
      expanded: expanded,
      label:
          '${context.tr(isUnread ? 'a11y.unread' : 'a11y.read')}. $title. $subtitle',
      onTap: onTap,
      child: AnimatedOpacity(
        opacity: isUnread ? 1 : 0.6,
        duration: const Duration(milliseconds: 250),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radius),
            side: BorderSide(
              color: isUnread ? scheme.primary : scheme.outlineVariant,
              width: isUnread ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  header,
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: expanded
                        ? fullText
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
