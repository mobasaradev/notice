import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../controller/notice_event.dart';
import '../controller/notices_controller.dart';

/// Shows the snackbar for a one-shot controller event (failures with Retry,
/// swipes with Undo). Never shows a raw error.
void showNoticeEventSnackBar(
  BuildContext context,
  NoticesController controller,
  NoticeEvent event,
) {
  final retry = context.tr('snack.retry').toUpperCase();
  final undo = context.tr('snack.undo').toUpperCase();

  final snackBar = switch (event) {
    MarkReadFailed(:final id) => _bar(
      context.tr('snack.markReadFailed'),
      retry,
      () => controller.markRead(id),
    ),
    MarkUnreadFailed(:final id) => _bar(
      context.tr('snack.markUnreadFailed'),
      retry,
      () => controller.markUnread(id),
    ),
    MarkAllFailed() => _bar(
      context.tr('snack.markAllFailed'),
      retry,
      controller.markAllRead,
    ),
    RefreshFailed() => _bar(context.tr('snack.refreshFailed')),
    ReadToggled(:final id, :final isRead) => _bar(
      context.tr(isRead ? 'snack.markedRead' : 'snack.markedUnread'),
      undo,
      () => isRead ? controller.markUnread(id) : controller.markRead(id),
    ),
  };

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(snackBar);
}

SnackBar _bar(String message, [String? actionLabel, VoidCallback? onAction]) =>
    SnackBar(
      content: Text(message),
      action: actionLabel == null
          ? null
          : SnackBarAction(label: actionLabel, onPressed: onAction!),
    );
