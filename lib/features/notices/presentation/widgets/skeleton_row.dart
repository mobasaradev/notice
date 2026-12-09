import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// One grey placeholder row: a tile and two bars.
class SkeletonRow extends StatelessWidget {
  const SkeletonRow({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final color = context.appColors.skeleton;
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(spacing.md),
          ),
        ),
        SizedBox(width: spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBar(color: color),
              SizedBox(height: spacing.sm),
              SkeletonBar(color: color, widthFactor: 0.55),
            ],
          ),
        ),
      ],
    );
  }
}

class SkeletonBar extends StatelessWidget {
  const SkeletonBar({required this.color, this.widthFactor = 1, super.key});

  final Color color;
  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: Alignment.centerLeft,
      widthFactor: widthFactor,
      child: Container(
        height: 12,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }
}
