import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controller/notices_controller.dart';
import '../helper/notice_snack_bar.dart';

/// Turns one-shot controller events into snackbars, then wraps [child] as is.
class NoticeEventListener extends ConsumerWidget {
  const NoticeEventListener({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(noticesControllerProvider.select((a) => a.value?.event), (
      _,
      event,
    ) {
      if (event == null) return;
      final controller = ref.read(noticesControllerProvider.notifier);
      controller.consumeEvent();
      showNoticeEventSnackBar(context, controller, event);
    });
    return child;
  }
}
