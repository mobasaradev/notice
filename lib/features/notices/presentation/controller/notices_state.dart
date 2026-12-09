import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/notice.dart';
import '../../domain/notice_filter.dart';

part 'notices_state.freezed.dart';

@freezed
abstract class NoticesState with _$NoticesState {
  const factory NoticesState({
    required List<Notice> items,
    @Default(NoticeFilter.all) NoticeFilter filter,
    String? expandedId,
    @Default(<String>{}) Set<String> pendingIds,
  }) = _NoticesState;

  const NoticesState._();

  int get unreadCount => items.where((notice) => !notice.isRead).length;

  List<Notice> get visible => items.where(filter.matches).toList();
}
