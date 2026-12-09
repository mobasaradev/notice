import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controller/notices_controller.dart';
import 'notices_content.dart';
import 'notices_error_view.dart';
import 'notices_skeleton.dart';

/// Chooses between skeleton, error and the loaded content.
class NoticesBody extends ConsumerWidget {
  const NoticesBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(noticesControllerProvider);
    return async.when(
      // Retry goes back to skeletons, so do not keep showing the old error.
      skipLoadingOnRefresh: false,
      loading: () => const NoticesSkeleton(),
      error: (_, _) => NoticesErrorView(
        onRetry: ref.read(noticesControllerProvider.notifier).reload,
      ),
      data: (state) => NoticesContent(state: state),
    );
  }
}
