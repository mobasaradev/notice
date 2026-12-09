import 'package:dio/dio.dart';

import '../domain/failures.dart';
import '../domain/notice.dart';
import '../domain/notices_repository.dart';
import 'notices_api.dart';
import 'read_state_local_source.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  NoticesRepositoryImpl(this._api, this._local);

  final NoticesApi _api;
  final ReadStateLocalSource _local;

  /// Ids from the last fetch, needed to persist "mark all read".
  List<String> _knownIds = const [];

  @override
  Future<List<Notice>> fetchNotices() => _guard(() async {
    final response = await _api.fetchNotices();
    final saved = _local.load();
    final notices = [
      for (final dto in response.notices)
        dto
            .toDomain(response.serverTime)
            .copyWith(isRead: saved[dto.id] ?? dto.isRead),
    ]..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    _knownIds = [for (final n in notices) n.id];
    return notices;
  });

  @override
  Future<void> markRead(String id) => _guard(() async {
    await _api.markRead(id);
    await _local.setRead([id], isRead: true);
  });

  @override
  Future<void> markUnread(String id) => _guard(() async {
    await _api.markUnread(id);
    await _local.setRead([id], isRead: false);
  });

  @override
  Future<int> markAllRead() => _guard(() async {
    final updated = await _api.markAllRead();
    await _local.setRead(_knownIds, isRead: true);
    return updated;
  });

  /// Turns any low-level error into a [Failure] the UI can handle kindly.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Failure {
      rethrow;
    } on DioException catch (e) {
      throw switch (e.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => const NetworkFailure(),
        DioExceptionType.badResponse => const ServerFailure(),
        _ => const UnknownFailure(),
      };
    } on Object {
      throw const UnknownFailure();
    }
  }
}
