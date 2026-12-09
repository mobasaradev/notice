import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/notice_filter.dart';
import 'state_message_view.dart';

/// The chosen filter matches nothing: "You're all caught up" for Unread,
/// a gentle note for a category.
class NoResultsView extends StatelessWidget {
  const NoResultsView({required this.filter, super.key});

  final NoticeFilter filter;

  @override
  Widget build(BuildContext context) {
    final caughtUp = filter == NoticeFilter.unread;
    return StateMessageView(
      icon: caughtUp ? Icons.done_all : Icons.inbox_outlined,
      iconColor: Theme.of(context).colorScheme.primary,
      iconBackground: context.appColors.tile,
      title: context.tr(
        caughtUp ? 'state.caughtUp.title' : 'state.noCategory.title',
      ),
      message: context.tr(
        caughtUp ? 'state.caughtUp.body' : 'state.noCategory.body',
      ),
    );
  }
}
