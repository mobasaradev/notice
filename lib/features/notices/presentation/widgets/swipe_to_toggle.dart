import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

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
      background: _SwipeBackground(
        alignment: Alignment.centerLeft,
        icon: icon,
        label: label,
      ),
      secondaryBackground: _SwipeBackground(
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

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.alignment,
    required this.icon,
    required this.label,
  });

  final Alignment alignment;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: scheme.primary),
          SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: TextStyle(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
