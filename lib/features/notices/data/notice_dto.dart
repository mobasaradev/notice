import '../domain/notice.dart';

/// Wire format of one notice, exactly as the mock API returns it.
class NoticeDto {
  const NoticeDto({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.publishedAt,
    required this.daysAgo,
    required this.isRead,
    this.link,
  });

  factory NoticeDto.fromJson(Map<String, dynamic> json) => NoticeDto(
    id: json['id'] as String,
    category: json['category'] as String? ?? 'general',
    titleEn: json['title_en'] as String? ?? '',
    titleBn: json['title_bn'] as String? ?? '',
    bodyEn: json['body_en'] as String? ?? '',
    bodyBn: json['body_bn'] as String? ?? '',
    publishedAt: json['published_at'] as String,
    daysAgo: json['days_ago'] as int? ?? 0,
    isRead: json['is_read'] as bool? ?? false,
    link: json['link'] as String?,
  );

  final String id;
  final String category;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;

  /// Either a full ISO-8601 date-time or a time of day ("09:45:00") as in the
  /// brief. A time of day is combined with [daysAgo] and the server time.
  final String publishedAt;
  final int daysAgo;
  final bool isRead;
  final String? link;

  Notice toDomain(DateTime serverTime) => Notice(
    id: id,
    category: NoticeCategory.parse(category),
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: parsePublishedAt(publishedAt, daysAgo, serverTime),
    isRead: isRead,
    link: link,
  );

  /// The brief only gives a time of day. We place it [daysAgo] days before
  /// the server date, and never in the future relative to the server time.
  static DateTime parsePublishedAt(
    String value,
    int daysAgo,
    DateTime serverTime,
  ) {
    final full = DateTime.tryParse(value);
    if (full != null && value.contains('-')) return full.toLocal();

    final parts = value.split(':').map((p) => int.tryParse(p) ?? 0).toList();
    final server = serverTime.toLocal();
    var result = DateTime(
      server.year,
      server.month,
      server.day - daysAgo,
      parts.isNotEmpty ? parts[0] : 0,
      parts.length > 1 ? parts[1] : 0,
      parts.length > 2 ? parts[2] : 0,
    );
    if (result.isAfter(server)) {
      result = DateTime(
        result.year,
        result.month,
        result.day - 1,
        result.hour,
        result.minute,
        result.second,
      );
    }
    return result;
  }
}

class NoticesResponseDto {
  const NoticesResponseDto({required this.serverTime, required this.notices});

  factory NoticesResponseDto.fromJson(Map<String, dynamic> json) {
    final list = (json['notices'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    return NoticesResponseDto(
      serverTime:
          DateTime.tryParse(json['server_time'] as String? ?? '') ??
          DateTime.now(),
      notices: list.map(NoticeDto.fromJson).toList(),
    );
  }

  final DateTime serverTime;
  final List<NoticeDto> notices;
}
