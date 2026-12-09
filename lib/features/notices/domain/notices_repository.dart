import 'notice.dart';

/// What the presentation layer needs from the data layer.
/// Every method throws a `Failure` (see failures.dart) on error.
abstract interface class NoticesRepository {
  /// All notices, newest first, with the saved read state applied.
  Future<List<Notice>> fetchNotices();

  Future<void> markRead(String id);

  Future<void> markUnread(String id);

  /// Marks every notice read and returns how many were updated.
  Future<int> markAllRead();
}
