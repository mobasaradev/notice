import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice/core/debug/debug_flags.dart';
import 'package:notice/features/notices/data/mock_notices_adapter.dart';
import 'package:notice/features/notices/data/notices_api.dart';
import 'package:notice/features/notices/data/notices_repository_impl.dart';
import 'package:notice/features/notices/data/read_state_local_source.dart';
import 'package:notice/features/notices/domain/failures.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DebugFlags flags;

  /// A fresh "app run": new fake server memory, same local storage.
  Future<NoticesRepositoryImpl> boot({bool online = true}) async {
    final prefs = await SharedPreferences.getInstance();
    final dio = Dio(BaseOptions(baseUrl: 'https://mock.test'));
    dio.httpClientAdapter = MockNoticesAdapter(
      assetLoader: () async => File('assets/mock/notices.json').readAsString(),
      flags: flags,
      config: const MockApiConfig.instant(),
      isOnline: () async => online,
    );
    return NoticesRepositoryImpl(NoticesApi(dio), ReadStateLocalSource(prefs));
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    flags = DebugFlags();
  });

  test('loads 12 notices, newest first', () async {
    final notices = await (await boot()).fetchNotices();
    expect(notices, hasLength(12));
    for (var i = 1; i < notices.length; i++) {
      expect(
        notices[i - 1].publishedAt.isBefore(notices[i].publishedAt),
        isFalse,
      );
    }
    expect(notices.where((n) => !n.isRead), hasLength(6));
  });

  test('the unread filter endpoint only returns unread notices', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://mock.test'));
    dio.httpClientAdapter = MockNoticesAdapter(
      assetLoader: () async => File('assets/mock/notices.json').readAsString(),
      flags: flags,
      config: const MockApiConfig.instant(),
    );
    final response = await NoticesApi(dio).fetchNotices(unreadOnly: true);
    expect(response.notices, hasLength(6));
    expect(response.notices.every((n) => !n.isRead), isTrue);
  });

  test('a read survives an app restart', () async {
    final first = await boot();
    await first.fetchNotices();
    await first.markRead('n_001');

    final afterRestart = await (await boot()).fetchNotices();
    expect(afterRestart.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
  });

  test('mark all read persists and unread can be restored', () async {
    final repo = await boot();
    await repo.fetchNotices();
    expect(await repo.markAllRead(), 6);
    await repo.markUnread('n_003');

    final afterRestart = await (await boot()).fetchNotices();
    expect(afterRestart.where((n) => !n.isRead).map((n) => n.id), ['n_003']);
  });

  test('a failing save throws a Failure and saves nothing', () async {
    final repo = await boot();
    await repo.fetchNotices();
    flags.failNextSave = true;

    await expectLater(repo.markRead('n_001'), throwsA(isA<ServerFailure>()));
    expect(flags.failNextSave, isFalse, reason: 'switch turns itself off');

    final notices = await (await boot()).fetchNotices();
    expect(notices.firstWhere((n) => n.id == 'n_001').isRead, isFalse);
  });

  test('a failing load throws once, then works', () async {
    final repo = await boot();
    flags.failNextLoad = true;
    await expectLater(repo.fetchNotices(), throwsA(isA<ServerFailure>()));
    expect(await repo.fetchNotices(), isNotEmpty);
  });

  test('the empty switch returns an empty list', () async {
    final repo = await boot();
    flags.emptyResponse = true;
    expect(await repo.fetchNotices(), isEmpty);
  });

  test('with no internet, load and save fail as a NetworkFailure', () async {
    final offline = await boot(online: false);
    await expectLater(offline.fetchNotices(), throwsA(isA<NetworkFailure>()));
    await expectLater(
      offline.markRead('n_001'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
