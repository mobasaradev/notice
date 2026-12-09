import 'package:dio/dio.dart';

import 'notice_dto.dart';

/// Thin wrapper over the four mock endpoints (plus `/unread` for the swipe
/// undo bonus). It only talks HTTP and parses JSON.
class NoticesApi {
  const NoticesApi(this._dio);

  final Dio _dio;

  Future<NoticesResponseDto> fetchNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );
    return NoticesResponseDto.fromJson(response.data!);
  }

  Future<void> markRead(String id) => _dio.post<void>('/notices/$id/read');

  Future<void> markUnread(String id) => _dio.post<void>('/notices/$id/unread');

  Future<int> markAllRead() async {
    final response = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    return response.data?['updated'] as int? ?? 0;
  }
}
