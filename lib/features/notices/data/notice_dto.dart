import '../domain/notice.dart';

class NoticeDto {
  const NoticeDto({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.timeOfDay,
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
    timeOfDay: json['published_at'] as String,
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
  final String timeOfDay;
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
    publishedAt: _publishedAt(serverTime.toLocal()),
    isRead: isRead,
    link: link,
  );

  DateTime _publishedAt(DateTime now) {
    final parts = timeOfDay.split(':').map(int.parse).toList();
    final published = DateTime(
      now.year,
      now.month,
      now.day - daysAgo,
      parts[0],
      parts[1],
      parts[2],
    );
    final isInTheFuture = published.isAfter(now);
    return isInTheFuture
        ? published.subtract(const Duration(days: 1))
        : published;
  }
}

class NoticesResponseDto {
  const NoticesResponseDto({required this.serverTime, required this.notices});

  factory NoticesResponseDto.fromJson(Map<String, dynamic> json) {
    final noticeList = (json['notices'] as List).cast<Map<String, dynamic>>();
    return NoticesResponseDto(
      serverTime: DateTime.parse(json['server_time'] as String),
      notices: noticeList.map(NoticeDto.fromJson).toList(),
    );
  }

  final DateTime serverTime;
  final List<NoticeDto> notices;
}
