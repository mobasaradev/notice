import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

enum NoticeCategory {
  exams,
  classes,
  general;

  static NoticeCategory parse(String value) => NoticeCategory.values.firstWhere(
    (c) => c.name == value,
    orElse: () => NoticeCategory.general,
  );
}

/// A single notice. Pure domain model: no Flutter, no Dio, no JSON.
@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,

    /// Optional link, shown as an attachment chip.
    String? link,
  }) = _Notice;

  const Notice._();

  /// Falls back to English when the Bangla text is missing.
  String title(String languageCode) =>
      languageCode == 'bn' && titleBn.isNotEmpty ? titleBn : titleEn;

  String body(String languageCode) =>
      languageCode == 'bn' && bodyBn.isNotEmpty ? bodyBn : bodyEn;
}
