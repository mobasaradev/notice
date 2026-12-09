import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/notice.dart';

/// Opens a notice's link; says so kindly if it cannot be opened.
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
  if (!opened) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failedMessage)));
  }
}
