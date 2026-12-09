import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/notice_filter.dart';
import '../helper/notice_filter_label.dart';

/// All / Unread plus a chip per category (bonus), wrapping onto a second row
/// like the wireframe.
class FilterChips extends StatelessWidget {
  const FilterChips({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final NoticeFilter selected;
  final ValueChanged<NoticeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      label: context.tr('a11y.filters'),
      child: Wrap(
        spacing: spacing.sm,
        runSpacing: spacing.xs,
        children: [
          for (final filter in NoticeFilter.values)
            ChoiceChip(
              selected: filter == selected,
              onSelected: (_) => onSelected(filter),
              label: Text(filter.label(context)),
              labelStyle: TextStyle(
                fontWeight: FontWeight.w600,
                color: filter == selected ? scheme.onPrimary : scheme.primary,
              ),
              side: BorderSide(color: scheme.primary),
              materialTapTargetSize: MaterialTapTargetSize.padded,
            ),
        ],
      ),
    );
  }
}
