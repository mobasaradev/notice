import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/helper/notice_time_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/notice.dart';
import 'category_tile.dart';
import 'new_badge.dart';
import 'notice_body.dart';

/// One notice. Opens in place: tapping shows the full text under the title.
///
/// Unread is shown with more than colour: a "New" label, a bold title and a
/// stronger border. Read cards fade back.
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
    final spacing = context.spacing;
    final lang = context.locale.languageCode;
    final unread = !notice.isRead;

    final title = notice.title(lang);
    final meta =
        '${formatNoticeTime(context, notice.publishedAt, DateTime.now())}'
        ' · ${context.tr('category.${notice.category.name}')}';

    return Semantics(
      container: true,
      button: true,
      expanded: expanded,
      label:
          '${context.tr(unread ? 'a11y.unread' : 'a11y.read')}. $title. $meta',
      onTap: onTap,
      child: AnimatedOpacity(
        opacity: unread ? 1 : 0.6,
        duration: const Duration(milliseconds: 250),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(spacing.radius),
            side: BorderSide(
              color: unread ? scheme.primary : scheme.outlineVariant,
              width: unread ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CategoryTile(category: notice.category),
                      SizedBox(width: spacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: expanded ? null : 2,
                              overflow: expanded
                                  ? TextOverflow.visible
                                  : TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: unread
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: spacing.xs),
                            Text(
                              meta,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (unread) ...[
                        SizedBox(width: spacing.sm),
                        NewBadge(label: context.tr('badge.new')),
                      ],
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: expanded
                        ? NoticeBody(
                            text: notice.body(lang),
                            hasLink: notice.link != null,
                            onOpenLink: onOpenLink,
                          )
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
