import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'skeleton_row.dart';

/// Five grey placeholder rows with a soft pulse.
class NoticesSkeleton extends StatefulWidget {
  const NoticesSkeleton({super.key});

  @override
  State<NoticesSkeleton> createState() => _NoticesSkeletonState();
}

class _NoticesSkeletonState extends State<NoticesSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final Animation<double> _opacity = Tween<double>(
    begin: 0.45,
    end: 1,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void initState() {
    super.initState();
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Semantics(
      label: context.tr('a11y.loading'),
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: _opacity,
          child: ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.all(spacing.lg),
            itemCount: 5,
            separatorBuilder: (_, _) => SizedBox(height: spacing.lg),
            itemBuilder: (_, _) => const SkeletonRow(),
          ),
        ),
      ),
    );
  }
}
