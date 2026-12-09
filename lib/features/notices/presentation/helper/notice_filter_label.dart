import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../domain/notice_filter.dart';

extension NoticeFilterLabel on NoticeFilter {
  String label(BuildContext context) => switch (this) {
    NoticeFilter.all => context.tr('filter.all'),
    NoticeFilter.unread => context.tr('filter.unread'),
    _ => context.tr('category.$name'),
  };
}
