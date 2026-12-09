import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'swipe_background.dart';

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

    return Dismissible(
      key: ValueKey('dismiss_$id'),
      background: SwipeBackground(
        alignment: Alignment.centerLeft,
        icon: icon,
        label: label,
      ),
      secondaryBackground: SwipeBackground(
        alignment: Alignment.centerRight,
        icon: icon,
        label: label,
      ),
      confirmDismiss: (_) async {
        onToggle();
        return false;
      },
      child: child,
    );
  }
}
