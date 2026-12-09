import '../domain/failures.dart';
import '../domain/notice.dart';
import '../domain/notices_repository.dart';
import 'notices_api.dart';
import 'read_state_local_source.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  NoticesRepositoryImpl(this._api, this._localSource);

  final NoticesApi _api;
  final ReadStateLocalSource _localSource;

  List<String> _lastFetchedIds = const [];

  @override
  Future<List<Notice>> fetchNotices() => _guard(() async {
    final response = await _api.fetchNotices();
    final savedReadState = _localSource.load();

    final notices = [
      for (final dto in response.notices)
        dto
            .toDomain(response.serverTime)
            .copyWith(isRead: savedReadState[dto.id] ?? dto.isRead),
    ];
    notices.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

    _lastFetchedIds = [for (final notice in notices) notice.id];
    return notices;
  });

  @override
  Future<void> markRead(String id) => _guard(() async {
    await _api.markRead(id);
    await _localSource.setRead([id], isRead: true);
  });

  @override
  Future<void> markUnread(String id) => _guard(() async {
    await _api.markUnread(id);
    await _localSource.setRead([id], isRead: false);
  });

  @override
  Future<int> markAllRead() => _guard(() async {
    final updatedCount = await _api.markAllRead();
    await _localSource.setRead(_lastFetchedIds, isRead: true);
    return updatedCount;
  });

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Object {
      throw const Failure();
    }
  }
}
