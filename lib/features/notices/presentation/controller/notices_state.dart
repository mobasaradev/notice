import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/notice.dart';
import '../../domain/notice_filter.dart';
import 'notice_event.dart';

part 'notices_state.freezed.dart';

@freezed
abstract class NoticesState with _$NoticesState {
  const factory NoticesState({
    required List<Notice> items,
    @Default(NoticeFilter.all) NoticeFilter filter,

    /// The card that is currently open (only one at a time).
    String? expandedId,

    /// Ids with a save in flight. Used to ignore double taps.
    @Default(<String>{}) Set<String> pendingIds,

    /// Ids that stay on screen in the Unread filter after being read, so a
    /// card does not vanish under the user's finger.
    @Default(<String>{}) Set<String> stickyIds,
    @Default(false) bool isMarkingAll,
    NoticeEvent? event,
  }) = _NoticesState;

  const NoticesState._();

  int get unreadCount => items.where((n) => !n.isRead).length;

  List<Notice> get visible => [
    for (final n in items)
      if (filter.matches(n) || stickyIds.contains(n.id)) n,
  ];
}
