import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../controller/notices_controller.dart';
import '../controller/notices_state.dart';
import 'filter_chips.dart';
import 'no_results_view.dart';
import 'notices_empty_view.dart';
import 'notices_list.dart';
import 'refreshable_view.dart';

/// The loaded screen: filter chips above the list (or an empty view).
class NoticesContent extends ConsumerWidget {
  const NoticesContent({required this.state, super.key});

  final NoticesState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(noticesControllerProvider.notifier);
    final spacing = context.spacing;

    if (state.items.isEmpty) {
      return RefreshableView(
        onRefresh: controller.refresh,
        child: const NoticesEmptyView(),
      );
    }

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            spacing.lg,
            spacing.xs,
            spacing.lg,
            spacing.sm,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilterChips(
              selected: state.filter,
              onSelected: controller.setFilter,
            ),
          ),
        ),
        Expanded(
          child: state.visible.isEmpty
              ? RefreshableView(
                  onRefresh: controller.refresh,
                  child: NoResultsView(filter: state.filter),
                )
              : NoticesList(state: state),
        ),
      ],
    );
  }
}
