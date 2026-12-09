import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice/core/di/app_providers.dart';
import 'package:notice/features/notices/domain/failures.dart';
import 'package:notice/features/notices/domain/notice_filter.dart';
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

  test('a failed save rolls the notice back to unread', () async {
    final controller = await start();
    repo.saveFailure = const Failure();

    final saved = await controller.setRead('a', isRead: true);

    expect(saved, isFalse);
    expect(isRead('a'), isFalse);
    expect(current().unreadCount, 2);
    expect(current().pendingIds, isEmpty);
  });

  test('retry after a rollback works', () async {
    final controller = await start();
    repo.saveFailure = const Failure();
    await controller.setRead('a', isRead: true);
    expect(isRead('a'), isFalse);

    await controller.setRead('a', isRead: true);
    expect(isRead('a'), isTrue);
  });

  test('a double tap only saves once', () async {
    final controller = await start();
    repo.gate = Completer<void>();

    final first = controller.setRead('a', isRead: true);
    final second = controller.setRead('a', isRead: true);
    repo.gate!.complete();
    await Future.wait([first, second]);

    expect(repo.calls.where((c) => c == 'read:a'), hasLength(1));
  });

  test('mark all read changes everything and can be rolled back', () async {
    final controller = await start();
    repo.saveFailure = const Failure();

    expect(await controller.markAllRead(), isFalse);

    expect(current().unreadCount, 2, reason: 'a and b are unread again');
    expect(isRead('c'), isTrue, reason: 'already-read stays read');
    expect(current().pendingIds, isEmpty);

    expect(await controller.markAllRead(), isTrue);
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

  test('a failed change to unread rolls back to read', () async {
    final controller = await start();
    repo.saveFailure = const Failure();

    final saved = await controller.setRead('c', isRead: false);

    expect(saved, isFalse);
    expect(isRead('c'), isTrue);
  });

  test('a notice leaves the Unread filter as soon as it is read', () async {
    final controller = await start();
    controller.setFilter(NoticeFilter.unread);
    expect(current().visible.map((n) => n.id), ['a', 'b']);

    await controller.setRead('a', isRead: true);
    expect(current().visible.map((n) => n.id), ['b']);
  });

  test('refresh does not undo a save that is still in flight', () async {
    final controller = await start();
    repo.gate = Completer<void>();
    final save = controller.setRead('a', isRead: true);

    await controller.refresh(); // server still says "a" is unread
    expect(isRead('a'), isTrue);

    repo.gate!.complete();
    await save;
  });

  test('a failed refresh keeps the list and reports it', () async {
    final controller = await start();
    repo.loadFailure = const Failure();

    expect(await controller.refresh(), isFalse);

    expect(current().items, hasLength(3));
  });

  test('a failed first load becomes an error, and reload recovers', () async {
    repo.loadFailure = const Failure();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [noticesRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    final sub = container.listen(noticesControllerProvider, (_, _) {});

    await expectLater(
      container.read(noticesControllerProvider.future),
      throwsA(isA<Failure>()),
    );
    expect(container.read(noticesControllerProvider).hasError, isTrue);

    repo.loadFailure = null;
    container.read(noticesControllerProvider.notifier).reload();
    await container.read(noticesControllerProvider.future);
    expect(container.read(noticesControllerProvider).hasValue, isTrue);
    sub.close();
  });
}
