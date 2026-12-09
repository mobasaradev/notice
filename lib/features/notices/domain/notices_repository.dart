import 'notice.dart';

abstract interface class NoticesRepository {
  Future<List<Notice>> fetchNotices();

  Future<void> markRead(String id);

  Future<void> markUnread(String id);

  Future<int> markAllRead();
}
