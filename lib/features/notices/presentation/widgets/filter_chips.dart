import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/notice_filter.dart';
import '../helper/notice_extensions.dart';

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
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      label: context.tr('a11y.filters'),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          for (final filter in NoticeFilter.values)
            ChoiceChip(
              selected: filter == selected,
              onSelected: (_) => onSelected(filter),
              label: Text(filter.label(context)),
              labelStyle: TextStyle(
                fontWeight: FontWeight.w600,
                color: filter == selected
                    ? scheme.onPrimary
                    : scheme.onSurfaceVariant,
              ),
              side: filter == selected ? BorderSide.none : null,
              materialTapTargetSize: MaterialTapTargetSize.padded,
            ),
        ],
      ),
    );
  }
}
