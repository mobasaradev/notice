import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice/core/di/app_providers.dart';
import 'package:notice/features/notices/domain/failures.dart';
import 'package:notice/features/notices/domain/notice_filter.dart';
import 'package:notice/features/notices/presentation/controller/notice_event.dart';
import 'package:notice/features/notices/presentation/controller/notices_controller.dart';
import 'package:notice/features/notices/presentation/controller/notices_state.dart';

import '../../../../support/fakes.dart';

void main() {
  late FakeNoticesRepository repo;
  late ProviderContainer container;

  Future<NoticesController> start() async {
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [noticesRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    // The screen watches this provider in the app; keep it alive here too.
    container.listen(noticesControllerProvider, (_, _) {});
    await container.read(noticesControllerProvider.future);
    return container.read(noticesControllerProvider.notifier);
  }

  NoticesState current() =>
      container.read(noticesControllerProvider).requireValue;
  bool isRead(String id) =>
      current().items.firstWhere((n) => n.id == id).isRead;

  setUp(() {
    repo = FakeNoticesRepository([
      makeNotice('a'),
      makeNotice('b'),
      makeNotice('c', isRead: true),
    ]);
  });

  test(
    'opening an unread notice marks it read at once, before the save',
    () async {
      final controller = await start();
      repo.gate = Completer<void>();

      controller.toggleExpand('a');
      await Future<void>.delayed(Duration.zero);

      expect(current().expandedId, 'a');
      expect(isRead('a'), isTrue, reason: 'optimistic');
      expect(current().unreadCount, 1, reason: 'badge counts down at once');
      expect(current().pendingIds, {'a'});

      repo.gate!.complete();
      await Future<void>.delayed(Duration.zero);
      expect(current().pendingIds, isEmpty);
      expect(isRead('a'), isTrue);
    },
  );

  test('a failed save rolls the notice back to unread with an event', () async {
    final controller = await start();
    repo.saveFailure = const ServerFailure();

    await controller.markRead('a');

    expect(isRead('a'), isFalse);
    expect(current().unreadCount, 2);
    expect(current().pendingIds, isEmpty);
    expect(current().event, isA<MarkReadFailed>());
    expect((current().event! as MarkReadFailed).id, 'a');
  });

  test('retry after a rollback works', () async {
    final controller = await start();
    repo.saveFailure = const NetworkFailure();
    await controller.markRead('a');
    expect(isRead('a'), isFalse);

    await controller.markRead('a');
    expect(isRead('a'), isTrue);
  });

  test('a double tap only saves once', () async {
    final controller = await start();
    repo.gate = Completer<void>();

    final first = controller.markRead('a');
    final second = controller.markRead('a');
    repo.gate!.complete();
    await Future.wait([first, second]);

    expect(repo.calls.where((c) => c == 'read:a'), hasLength(1));
  });

  test('mark all read changes everything and can be rolled back', () async {
    final controller = await start();
    repo.saveFailure = const ServerFailure();

    await controller.markAllRead();

    expect(current().unreadCount, 2, reason: 'a and b are unread again');
    expect(isRead('c'), isTrue, reason: 'already-read stays read');
    expect(current().isMarkingAll, isFalse);
    expect(current().event, isA<MarkAllFailed>());

    await controller.markAllRead();
    expect(current().unreadCount, 0);
  });

  test('mark all read ignores a second tap while saving', () async {
    final controller = await start();
    repo.gate = Completer<void>();

    final first = controller.markAllRead();
    final second = controller.markAllRead();
    repo.gate!.complete();
    await Future.wait([first, second]);

    expect(repo.calls.where((c) => c == 'read-all'), hasLength(1));
  });

  test('swipe toggles read state and announces it for undo', () async {
    final controller = await start();

    await controller.toggleRead('a');
    expect(isRead('a'), isTrue);
    expect(current().event, isA<ReadToggled>());

    await controller.toggleRead('a');
    expect(isRead('a'), isFalse);
  });

  test('a failed swipe to unread rolls back to read', () async {
    final controller = await start();
    repo.saveFailure = const ServerFailure();

    await controller.toggleRead('c');

    expect(isRead('c'), isTrue);
    expect(current().event, isA<MarkUnreadFailed>());
  });

  test(
    'a read notice stays visible in the Unread filter until you leave',
    () async {
      final controller = await start();
      controller.setFilter(NoticeFilter.unread);
      expect(current().visible.map((n) => n.id), ['a', 'b']);

      await controller.markRead('a');
      expect(current().visible.map((n) => n.id), ['a', 'b']);

      controller.setFilter(NoticeFilter.all);
      controller.setFilter(NoticeFilter.unread);
      expect(current().visible.map((n) => n.id), ['b']);
    },
  );

  test('refresh does not undo a save that is still in flight', () async {
    final controller = await start();
    repo.gate = Completer<void>();
    final save = controller.markRead('a');

    await controller.refresh(); // server still says "a" is unread
    expect(isRead('a'), isTrue);

    repo.gate!.complete();
    await save;
  });

  test('a failed refresh keeps the list and reports it', () async {
    final controller = await start();
    repo.loadFailure = const NetworkFailure();

    await controller.refresh();

    expect(current().items, hasLength(3));
    expect(current().event, isA<RefreshFailed>());
  });

  test('a failed first load becomes an error, and reload recovers', () async {
    repo.loadFailure = const NetworkFailure();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [noticesRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    final sub = container.listen(noticesControllerProvider, (_, _) {});

    await expectLater(
      container.read(noticesControllerProvider.future),
      throwsA(isA<NetworkFailure>()),
    );
    expect(container.read(noticesControllerProvider).hasError, isTrue);

    repo.loadFailure = null;
    container.read(noticesControllerProvider.notifier).reload();
    await container.read(noticesControllerProvider.future);
    expect(container.read(noticesControllerProvider).hasValue, isTrue);
    sub.close();
  });
}
