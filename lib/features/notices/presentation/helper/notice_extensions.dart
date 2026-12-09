import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/notice.dart';
import '../../domain/notice_filter.dart';

extension NoticeCategoryIcon on NoticeCategory {
  IconData get icon => switch (this) {
    NoticeCategory.exams => Icons.assignment_outlined,
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.general => Icons.campaign_outlined,
  };
}

extension NoticeFilterLabel on NoticeFilter {
  String label(BuildContext context) => switch (this) {
    NoticeFilter.all => context.tr('filter.all'),
    NoticeFilter.unread => context.tr('filter.unread'),
    _ => context.tr('category.$name'),
  };
}
