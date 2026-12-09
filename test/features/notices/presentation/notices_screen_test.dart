import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice/app.dart';
import 'package:notice/core/di/app_providers.dart';
import 'package:notice/features/notices/domain/failures.dart';
import 'package:notice/features/notices/presentation/widgets/notice_sheet.dart';
import 'package:notice/features/notices/presentation/widgets/notices_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/fakes.dart';

/// Reads the translation files from disk, so tests do not depend on the
/// timing of Flutter's asset bundle.
class _FileAssetLoader extends AssetLoader {
  const _FileAssetLoader();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) {
    final file = File('$path/${locale.languageCode}.json');
    return Future.value(
      jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
    );
  }
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  Future<void> pumpApp(WidgetTester tester, FakeNoticesRepository repo) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('en'),
        path: 'assets/translations',
        assetLoader: const _FileAssetLoader(),
        child: ProviderScope(
          retry: (_, _) => null,
          overrides: [noticesRepositoryProvider.overrideWithValue(repo)],
          child: const NoticeApp(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  FakeNoticesRepository sample() => FakeNoticesRepository([
    makeNotice('a'),
    makeNotice('b'),
    makeNotice('c', isRead: true),
  ]);

  testWidgets('loading shows skeletons, then the list', (tester) async {
    final repo = sample()..loadGate = Completer<void>();
    await pumpApp(tester, repo);

    expect(find.byType(NoticesSkeleton), findsOneWidget);
    expect(find.text('Title a'), findsNothing);

    repo.loadGate!.complete();
    await tester.pump();
    await tester.pump();

    expect(find.byType(NoticesSkeleton), findsNothing);
    expect(find.text('Title a'), findsOneWidget);
    expect(find.text('New'), findsNWidgets(2));
  });

  testWidgets('empty state', (tester) async {
    await pumpApp(tester, FakeNoticesRepository([]));

    expect(find.text('No notices yet'), findsOneWidget);
    expect(find.text('New notices from your school show up here'), findsOne);
  });

  testWidgets('error state with a Retry that works', (tester) async {
    final repo = sample()..loadFailure = const Failure();
    await pumpApp(tester, repo);

    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);

    repo.loadFailure = null; // "internet is back"
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Title a'), findsOneWidget);
  });

  testWidgets('tapping a notice opens a bottom sheet and marks it read', (
    tester,
  ) async {
    await pumpApp(tester, sample());
    expect(find.text('Body a'), findsNothing);
    expect(find.text('New'), findsNWidgets(2));

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();

    expect(find.byType(NoticeSheet), findsOneWidget);
    expect(find.text('Body a'), findsOneWidget);
    expect(find.text('New'), findsOneWidget, reason: 'badge counted down');
  });

  testWidgets('a failed save rolls back and offers Retry', (tester) async {
    final repo = sample()..saveFailure = const Failure();
    await pumpApp(tester, repo);

    await tester.tap(find.text('Title a'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('New'), findsNWidgets(2), reason: 'rolled back');
    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(find.text('RETRY'), findsOneWidget);
    expect(find.textContaining('Failure'), findsNothing);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RETRY'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('Unread filter shows "all caught up" when nothing is unread', (
    tester,
  ) async {
    await pumpApp(
      tester,
      FakeNoticesRepository([makeNotice('c', isRead: true)]),
    );

    await tester.tap(find.text('Unread'));
    await tester.pump();

    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('Mark all read counts the badge down to zero', (tester) async {
    await pumpApp(tester, sample());

    await tester.tap(find.text('Mark all read'));
    await tester.pump();
    await tester.pump();

    expect(find.text('New'), findsNothing);
  });

  testWidgets('debug switches reload the list in real time', (tester) async {
    final repo = sample();
    await pumpApp(tester, repo);
    expect(repo.calls.where((c) => c == 'fetch'), hasLength(1));

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Debug options'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Return an empty list'));
    await tester.pump();
    await tester.pump();

    expect(
      repo.calls.where((c) => c == 'fetch'),
      hasLength(2),
      reason: 'the list reloads without a manual refresh',
    );
  });
}
