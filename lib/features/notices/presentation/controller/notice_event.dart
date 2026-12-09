/// One-shot messages from the controller to the screen (snackbars).
///
/// Deliberately not `const`: each event is a fresh object, so two identical
/// failures in a row still count as two different events.
sealed class NoticeEvent {
  NoticeEvent();
}

final class MarkReadFailed extends NoticeEvent {
  MarkReadFailed(this.id);
  final String id;
}

final class MarkUnreadFailed extends NoticeEvent {
  MarkUnreadFailed(this.id);
  final String id;
}

final class MarkAllFailed extends NoticeEvent {
  MarkAllFailed();
}

final class RefreshFailed extends NoticeEvent {
  RefreshFailed();
}

/// A swipe changed the read state; the screen offers Undo.
final class ReadToggled extends NoticeEvent {
  ReadToggled(this.id, {required this.isRead});
  final String id;
  final bool isRead;
}
