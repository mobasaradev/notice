import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/notice.dart';
import '../notice_time_formatter.dart';

IconData categoryIcon(NoticeCategory category) => switch (category) {
  NoticeCategory.exams => Icons.assignment_outlined,
  NoticeCategory.classes => Icons.videocam_outlined,
  NoticeCategory.general => Icons.campaign_outlined,
};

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
    final colors = context.appColors;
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
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: colors.tile,
                          borderRadius: BorderRadius.circular(spacing.md),
                        ),
                        child: Icon(
                          categoryIcon(notice.category),
                          color: colors.onTile,
                        ),
                      ),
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
                        _NewBadge(label: context.tr('badge.new')),
                      ],
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: expanded
                        ? _Body(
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

class _NewBadge extends StatelessWidget {
  const _NewBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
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
            label,
            style: TextStyle(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.text,
    required this.hasLink,
    required this.onOpenLink,
  });

  final String text;
  final bool hasLink;
  final VoidCallback onOpenLink;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Padding(
      padding: EdgeInsets.only(top: spacing.md),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: Theme.of(context).textTheme.bodyLarge),
            if (hasLink) ...[
              SizedBox(height: spacing.md),
              ActionChip(
                avatar: const Icon(Icons.attach_file, size: 18),
                label: Text(context.tr('attachment.label')),
                onPressed: onOpenLink,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
