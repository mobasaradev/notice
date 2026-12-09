import 'notice.dart';

/// The chip row: All / Unread plus one chip per category (bonus).
enum NoticeFilter {
  all,
  unread,
  exams,
  classes,
  general;

  bool matches(Notice notice) => switch (this) {
    NoticeFilter.all => true,
    NoticeFilter.unread => !notice.isRead,
    NoticeFilter.exams => notice.category == NoticeCategory.exams,
    NoticeFilter.classes => notice.category == NoticeCategory.classes,
    NoticeFilter.general => notice.category == NoticeCategory.general,
  };

  NoticeCategory? get category => switch (this) {
    NoticeFilter.exams => NoticeCategory.exams,
    NoticeFilter.classes => NoticeCategory.classes,
    NoticeFilter.general => NoticeCategory.general,
    _ => null,
  };
}
