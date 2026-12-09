import 'package:flutter/material.dart';

import '../../domain/notice.dart';

extension NoticeCategoryIcon on NoticeCategory {
  IconData get icon => switch (this) {
    NoticeCategory.exams => Icons.assignment_outlined,
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.general => Icons.campaign_outlined,
  };
}
