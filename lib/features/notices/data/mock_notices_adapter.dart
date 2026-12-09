import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/debug/debug_flags.dart';

/// How long the fake server "thinks" before answering.
class MockApiConfig {
  const MockApiConfig({
    // The brief asks for a 5 second delay so the skeleton is clearly visible.
    this.loadDelay = const Duration(seconds: 5),
    // Saves are quicker so the optimistic update and rollback are easy to see.
    this.saveDelay = const Duration(milliseconds: 600),
  });

  /// No waiting, for tests.
  const MockApiConfig.instant()
    : loadDelay = Duration.zero,
      saveDelay = Duration.zero;

  final Duration loadDelay;
  final Duration saveDelay;
}

/// A fake server behind Dio. It answers the routes from the brief:
///
///   GET  /notices                -> { server_time, notices: [...] }
///   GET  /notices?filter=unread  -> same shape, only unread
///   POST /notices/{id}/read      -> { id, is_read: true }
///   POST /notices/{id}/unread    -> { id, is_read: false }   (swipe undo)
///   POST /notices/read-all       -> { updated: count }
///
/// Read flags live in memory here, so the next GET returns the new state.
class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter({
    required Future<String> Function() assetLoader,
    required DebugFlags flags,
    MockApiConfig config = const MockApiConfig(),
    Future<bool> Function() isOnline = _alwaysOnline,
  }) : _assetLoader = assetLoader,
       _flags = flags,
       _config = config,
       _isOnline = isOnline;

  static Future<bool> _alwaysOnline() async => true;

  final Future<String> Function() _assetLoader;
  final DebugFlags _flags;
  final MockApiConfig _config;

  /// Asked on every request: with no connection the fake server is
  /// unreachable, exactly like a real one.
  final Future<bool> Function() _isOnline;

  List<Map<String, dynamic>>? _notices;
  static final _singleRoute = RegExp(r'^/notices/([^/]+)/(read|unread)$');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final isLoad = options.method.toUpperCase() == 'GET';
    // The connection check runs while we wait, so it adds no extra delay.
    final delay = Future<void>.delayed(
      isLoad ? _config.loadDelay : _config.saveDelay,
    );
    final online = await _isOnline();
    await delay;
    if (!online) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'No internet connection',
      );
    }

    // Checked after the delay so the switch can be flipped while loading.
    final shouldFail = isLoad
        ? _flags.consumeLoadFailure()
        : _flags.consumeSaveFailure();
    if (shouldFail) return _json(500, {'error': 'mock_failure'});

    final notices = _notices ??= await _loadNotices();
    final path = options.uri.path;

    if (isLoad && path == '/notices') {
      // To test the empty state by hand, return `const []` here instead.
      final all = _flags.emptyResponse ? <Map<String, dynamic>>[] : notices;
      final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
      return _json(200, {
        'server_time': DateTime.now().toUtc().toIso8601String(),
        'notices': unreadOnly
            ? all.where((n) => n['is_read'] != true).toList()
            : all,
      });
    }

    if (!isLoad && path == '/notices/read-all') {
      var updated = 0;
      for (final notice in notices) {
        if (notice['is_read'] != true) {
          notice['is_read'] = true;
          updated++;
        }
      }
      return _json(200, {'updated': updated});
    }

    final match = _singleRoute.firstMatch(path);
    if (!isLoad && match != null) {
      final id = match.group(1)!;
      final markRead = match.group(2) == 'read';
      final index = notices.indexWhere((n) => n['id'] == id);
      if (index == -1) return _json(404, {'error': 'not_found'});
      notices[index]['is_read'] = markRead;
      return _json(200, {'id': id, 'is_read': markRead});
    }

    return _json(404, {'error': 'not_found'});
  }

  Future<List<Map<String, dynamic>>> _loadNotices() async {
    final decoded = jsonDecode(await _assetLoader()) as Map<String, dynamic>;
    return (decoded['notices'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map((n) => Map<String, dynamic>.of(n))
        .toList();
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
