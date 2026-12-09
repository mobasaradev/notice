import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'state_message_view.dart';

/// Nothing at all from the server.
class NoticesEmptyView extends StatelessWidget {
  const NoticesEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    return StateMessageView(
      icon: Icons.campaign_outlined,
      iconColor: Theme.of(context).colorScheme.primary,
      iconBackground: context.appColors.tile,
      title: context.tr('state.empty.title'),
      message: context.tr('state.empty.body'),
    );
  }
}
