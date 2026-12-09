import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// The part of a card that appears when it opens: full text and attachment.
class NoticeBody extends StatelessWidget {
  const NoticeBody({
    required this.text,
    required this.hasLink,
    required this.onOpenLink,
    super.key,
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
