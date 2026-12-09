import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/notice.dart';
import '../controller/notices_controller.dart';

void showNoticeSnackBar(
  ScaffoldMessengerState messenger,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        persist: false,
        duration: const Duration(seconds: 2),
        dismissDirection: DismissDirection.horizontal,
        content: Dismissible(
          key: UniqueKey(),
          direction: DismissDirection.down,
          onDismissed: (_) => messenger.hideCurrentSnackBar(),
          child: SizedBox(width: double.infinity, child: Text(message)),
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction!),
      ),
    );
}

Future<void> runWithRetry(
  BuildContext context,
  Future<bool> Function() action,
  String failedMessageKey,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final failedMessage = context.tr(failedMessageKey);
  final retryLabel = context.tr('snack.retry').toUpperCase();

  if (await action()) return;

  showNoticeSnackBar(
    messenger,
    failedMessage,
    actionLabel: retryLabel,
    onAction: () {
      if (context.mounted) runWithRetry(context, action, failedMessageKey);
    },
  );
}

Future<void> setNoticeRead(
  BuildContext context,
  NoticesController controller,
  String id, {
  required bool isRead,
}) {
  return runWithRetry(
    context,
    () => controller.setRead(id, isRead: isRead),
    isRead ? 'snack.markReadFailed' : 'snack.markUnreadFailed',
  );
}

void toggleNoticeWithUndo(
  BuildContext context,
  NoticesController controller,
  Notice notice,
) {
  final isRead = !notice.isRead;
  showNoticeSnackBar(
    ScaffoldMessenger.of(context),
    context.tr(isRead ? 'snack.markedRead' : 'snack.markedUnread'),
    actionLabel: context.tr('snack.undo').toUpperCase(),
    onAction: () {
      if (context.mounted) {
        setNoticeRead(context, controller, notice.id, isRead: !isRead);
      }
    },
  );
  setNoticeRead(context, controller, notice.id, isRead: isRead);
}

Future<void> refreshNotices(
  BuildContext context,
  NoticesController controller,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final failedMessage = context.tr('snack.refreshFailed');
  if (!await controller.refresh()) showNoticeSnackBar(messenger, failedMessage);
}

Future<void> openNoticeLink(BuildContext context, Notice notice) async {
  final link = notice.link;
  if (link == null) return;
  final messenger = ScaffoldMessenger.of(context);
  final failedMessage = context.tr('attachment.openFailed');

  var opened = false;
  try {
    opened = await launchUrl(
      Uri.parse(link),
      mode: LaunchMode.externalApplication,
    );
  } on Object {
    opened = false;
  }
  if (!opened) showNoticeSnackBar(messenger, failedMessage);
}
