import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/app_providers.dart';
import '../../domain/failures.dart';
import '../../domain/notice.dart';
import '../../domain/notice_filter.dart';
import '../../domain/notices_repository.dart';
import 'notices_state.dart';

part 'notices_controller.g.dart';

@riverpod
class NoticesController extends _$NoticesController {
  bool _isRefreshing = false;

  NoticesRepository get _repository => ref.read(noticesRepositoryProvider);

  @override
  Future<NoticesState> build() async {
    return NoticesState(items: await _repository.fetchNotices());
  }

  void reload() => ref.invalidateSelf();

  Future<bool> refresh() async {
    if (state.value == null) {
      reload();
      return true;
    }
    if (_isRefreshing) return true;

    _isRefreshing = true;
    try {
      final fresh = await _repository.fetchNotices();
      if (ref.mounted) {
        _update(
          (s) => s.copyWith(items: _keepPending(s, fresh), expandedId: null),
        );
      }
      return true;
    } on Failure {
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

  void setFilter(NoticeFilter filter) {
    _update((s) => s.copyWith(filter: filter, expandedId: null));
  }

  Future<bool> toggleExpand(String id) async {
    final isOpen = state.value?.expandedId == id;
    _update((s) => s.copyWith(expandedId: isOpen ? null : id));
    return isOpen || await setRead(id, isRead: true);
  }

  Future<bool> setRead(String id, {required bool isRead}) {
    return _save(
      {id},
      isRead: isRead,
      save: () {
        return isRead ? _repository.markRead(id) : _repository.markUnread(id);
      },
    );
  }

  Future<bool> markAllRead() {
    final pendingIds = state.value?.pendingIds ?? const <String>{};
    final unreadIds = {
      for (final notice in state.value?.items ?? const <Notice>[])
        if (!notice.isRead && !pendingIds.contains(notice.id)) notice.id,
    };
    return _save(unreadIds, isRead: true, save: _repository.markAllRead);
  }

  Future<bool> _save(
    Set<String> ids, {
    required bool isRead,
    required Future<void> Function() save,
  }) async {
    final current = state.value;
    if (current == null || ids.isEmpty) return true;
    if (ids.any(current.pendingIds.contains)) return true;

    _update(
      (s) => s.copyWith(
        items: _withReadState(s.items, ids, isRead),
        pendingIds: {...s.pendingIds, ...ids},
      ),
    );

    try {
      await save();
      if (ref.mounted) _finish(ids);
      return true;
    } on Failure {
      if (ref.mounted) {
        _finish(ids, rollbackTo: !isRead);
      }
      return false;
    }
  }

  void _finish(Set<String> ids, {bool? rollbackTo}) {
    _update(
      (s) => s.copyWith(
        items: rollbackTo == null
            ? s.items
            : _withReadState(s.items, ids, rollbackTo),
        pendingIds: s.pendingIds.difference(ids),
        expandedId: rollbackTo != null && ids.contains(s.expandedId)
            ? null
            : s.expandedId,
      ),
    );
  }

  List<Notice> _keepPending(NoticesState s, List<Notice> fresh) {
    final localReadState = {for (final n in s.items) n.id: n.isRead};
    return [
      for (final notice in fresh)
        if (s.pendingIds.contains(notice.id))
          notice.copyWith(isRead: localReadState[notice.id] ?? notice.isRead)
        else
          notice,
    ];
  }

  List<Notice> _withReadState(
    List<Notice> items,
    Set<String> ids,
    bool isRead,
  ) {
    return [
      for (final notice in items)
        if (ids.contains(notice.id))
          notice.copyWith(isRead: isRead)
        else
          notice,
    ];
  }

  void _update(NoticesState Function(NoticesState) change) {
    final current = state.value;
    if (current != null) state = AsyncData(change(current));
  }
}
