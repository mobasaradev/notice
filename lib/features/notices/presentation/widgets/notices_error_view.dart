import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'state_message_view.dart';

/// The load failed: a kind message and a Retry button.
class NoticesErrorView extends StatelessWidget {
  const NoticesErrorView({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return StateMessageView(
      icon: Icons.warning_amber_rounded,
      iconColor: colors.onDangerSoft,
      iconBackground: colors.dangerSoft,
      title: context.tr('state.error.title'),
      message: context.tr('state.error.body'),
      action: FilledButton(
        onPressed: onRetry,
        child: Text(context.tr('state.retry')),
      ),
    );
  }
}
