import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/app_providers.dart';
import '../../domain/failures.dart';
import '../../domain/notice.dart';
import '../../domain/notice_filter.dart';
import '../../domain/notices_repository.dart';
import 'notice_event.dart';
import 'notices_state.dart';

part 'notices_controller.g.dart';

@riverpod
class NoticesController extends _$NoticesController {
  NoticesRepository get _repo => ref.read(noticesRepositoryProvider);

  bool _refreshing = false;

  @override
  Future<NoticesState> build() async {
    return NoticesState(items: await _repo.fetchNotices());
  }

  // ---- loading ----------------------------------------------------------

  /// Retry from the error view: back to skeletons and fetch again.
  void reload() => ref.invalidateSelf();

  /// Pull to refresh. Keeps the list on screen; on failure it says so kindly.
  Future<void> refresh() async {
    final current = state.value;
    if (current == null) return reload();
    if (_refreshing) return;
    _refreshing = true;
    try {
      final fresh = await _repo.fetchNotices();
      if (!ref.mounted) return;
      _update(
        (s) => s.copyWith(
          items: _mergeFresh(s, fresh),
          stickyIds: const {},
          expandedId: null,
        ),
      );
    } on Failure {
      if (!ref.mounted) return;
      _update((s) => s.copyWith(event: RefreshFailed()));
    } finally {
      _refreshing = false;
    }
  }

  /// Notices with a save in flight keep their local (optimistic) state, so a
  /// refresh can never undo a tap that has not been answered yet.
  List<Notice> _mergeFresh(NoticesState s, List<Notice> fresh) {
    if (s.pendingIds.isEmpty && !s.isMarkingAll) return fresh;
    final local = {for (final n in s.items) n.id: n};
    return [
      for (final n in fresh)
        if ((s.pendingIds.contains(n.id) || s.isMarkingAll) &&
            local[n.id] != null)
          n.copyWith(isRead: local[n.id]!.isRead)
        else
          n,
    ];
  }

  // ---- ui state ---------------------------------------------------------

  void setFilter(NoticeFilter filter) => _update(
    (s) => s.copyWith(filter: filter, stickyIds: const {}, expandedId: null),
  );

  /// Opens a card in place; opening an unread card marks it read straight away.
  void toggleExpand(String id) {
    final s = state.value;
    if (s == null) return;
    if (s.expandedId == id) {
      _update((s) => s.copyWith(expandedId: null));
      return;
    }
    _update((s) => s.copyWith(expandedId: id));
    unawaited(markRead(id));
  }

  void consumeEvent() => _update((s) => s.copyWith(event: null));

  // ---- read / unread ----------------------------------------------------

  Future<void> markRead(String id) => _setRead(id, true, announce: false);

  Future<void> markUnread(String id) => _setRead(id, false, announce: false);

  /// Swipe: flips the state and offers Undo.
  Future<void> toggleRead(String id) {
    final notice = _find(state.value, id);
    if (notice == null) return Future.value();
    return _setRead(id, !notice.isRead, announce: true);
  }

  /// Optimistic update with rollback.
  ///
  /// 1. Flip the notice at once (the badge counts down immediately).
  /// 2. Ask the repository to save.
  /// 3. If that fails, flip it back and tell the screen to offer Retry.
  ///
  /// Ignored while a save for the same id is in flight (double-tap guard).
  Future<void> _setRead(
    String id,
    bool target, {
    required bool announce,
  }) async {
    final s = state.value;
    if (s == null || s.isMarkingAll || s.pendingIds.contains(id)) return;
    final notice = _find(s, id);
    if (notice == null || notice.isRead == target) return;

    state = AsyncData(
      s.copyWith(
        items: _withRead(s.items, {id}, target),
        pendingIds: {...s.pendingIds, id},
        stickyIds: {...s.stickyIds, id},
        event: announce ? ReadToggled(id, isRead: target) : s.event,
      ),
    );

    try {
      await (target ? _repo.markRead(id) : _repo.markUnread(id));
      if (!ref.mounted) return;
      _update((s) => s.copyWith(pendingIds: {...s.pendingIds}..remove(id)));
    } on Failure {
      if (!ref.mounted) return;
      _update(
        (s) => s.copyWith(
          items: _withRead(s.items, {id}, !target),
          pendingIds: {...s.pendingIds}..remove(id),
          expandedId: s.expandedId == id ? null : s.expandedId,
          event: target ? MarkReadFailed(id) : MarkUnreadFailed(id),
        ),
      );
    }
  }

  /// Marks everything read, with rollback of exactly the notices it changed.
  Future<void> markAllRead() async {
    final s = state.value;
    if (s == null || s.isMarkingAll) return;
    final ids = {
      for (final n in s.items)
        if (!n.isRead) n.id,
    };
    if (ids.isEmpty) return;

    state = AsyncData(
      s.copyWith(
        items: _withRead(s.items, ids, true),
        isMarkingAll: true,
        stickyIds: const {},
      ),
    );

    try {
      await _repo.markAllRead();
      if (!ref.mounted) return;
      _update((s) => s.copyWith(isMarkingAll: false));
    } on Failure {
      if (!ref.mounted) return;
      _update(
        (s) => s.copyWith(
          items: _withRead(s.items, ids, false),
          isMarkingAll: false,
          event: MarkAllFailed(),
        ),
      );
    }
  }

  // ---- helpers ----------------------------------------------------------

  void _update(NoticesState Function(NoticesState) change) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(change(current));
  }

  Notice? _find(NoticesState? s, String id) {
    if (s == null) return null;
    for (final n in s.items) {
      if (n.id == id) return n;
    }
    return null;
  }

  List<Notice> _withRead(List<Notice> items, Set<String> ids, bool isRead) => [
    for (final n in items) ids.contains(n.id) ? n.copyWith(isRead: isRead) : n,
  ];
}
