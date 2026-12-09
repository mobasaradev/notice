import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'widgets/notice_event_listener.dart';
import 'widgets/notices_app_bar.dart';
import 'widgets/notices_body.dart';

/// The single screen. All the pieces live in `widgets/`.
class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const NoticesAppBar(),
      body: NoticeEventListener(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: context.spacing.maxContentWidth,
              ),
              child: const NoticesBody(),
            ),
          ),
        ),
      ),
    );
  }
}
