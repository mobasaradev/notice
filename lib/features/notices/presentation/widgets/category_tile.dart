import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/notice.dart';
import '../helper/category_icon.dart';

/// Rounded square with the category icon.
class CategoryTile extends StatelessWidget {
  const CategoryTile({required this.category, super.key});

  final NoticeCategory category;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: colors.tile,
        borderRadius: BorderRadius.circular(context.spacing.md),
      ),
      child: Icon(category.icon, color: colors.onTile),
    );
  }
}
