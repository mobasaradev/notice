import 'dart:async';

import 'package:notice/features/notices/domain/failures.dart';
import 'package:notice/features/notices/domain/notice.dart';
import 'package:notice/features/notices/domain/notices_repository.dart';

Notice makeNotice(
  String id, {
  bool isRead = false,
  NoticeCategory category = NoticeCategory.general,
  String? link,
}) => Notice(
  id: id,
  category: category,
  titleEn: 'Title $id',
  titleBn: 'শিরোনাম $id',
  bodyEn: 'Body $id',
  bodyBn: 'বিবরণ $id',
  publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
  isRead: isRead,
  link: link,
);

/// In-memory repository. Saves wait for [gate] (when set) so tests can look at
/// the optimistic state before the save finishes.
class FakeNoticesRepository implements NoticesRepository {
  FakeNoticesRepository(this.notices);

  List<Notice> notices;
  Failure? loadFailure;
  Failure? saveFailure;
  Completer<void>? gate;

  /// When set, loads wait for it (to look at the skeleton).
  Completer<void>? loadGate;
  final calls = <String>[];

  @override
  Future<List<Notice>> fetchNotices() async {
    calls.add('fetch');
    await loadGate?.future;
    final failure = loadFailure;
    if (failure != null) throw failure;
    return List.of(notices);
  }

  Future<void> _save(String call) async {
    calls.add(call);
    await gate?.future;
    final failure = saveFailure;
    if (failure != null) {
      saveFailure = null; // fails once, like the debug switch
      throw failure;
    }
  }

  @override
  Future<void> markRead(String id) => _save('read:$id');

  @override
  Future<void> markUnread(String id) => _save('unread:$id');

  @override
  Future<int> markAllRead() async {
    await _save('read-all');
    return notices.where((n) => !n.isRead).length;
  }
}
