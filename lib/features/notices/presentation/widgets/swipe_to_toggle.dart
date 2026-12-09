import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Swipe either way to mark read / unread (bonus). The card never leaves the
/// list: [onToggle] runs and the dismiss is always cancelled.
class SwipeToToggle extends StatelessWidget {
  const SwipeToToggle({
    required this.id,
    required this.isRead,
    required this.onToggle,
    required this.child,
    super.key,
  });

  final String id;
  final bool isRead;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final label = context.tr(isRead ? 'swipe.markUnread' : 'swipe.markRead');
    final icon = isRead ? Icons.mark_email_unread_outlined : Icons.done_all;

    Widget background(Alignment alignment) => Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: context.spacing.xl),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(context.spacing.radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          SizedBox(width: context.spacing.sm),
          Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );

    return Dismissible(
      key: ValueKey('dismiss_$id'),
      background: background(Alignment.centerLeft),
      secondaryBackground: background(Alignment.centerRight),
      confirmDismiss: (_) async {
        onToggle();
        return false;
      },
      child: child,
    );
  }
}
