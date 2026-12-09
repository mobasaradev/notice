import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter({
    required this.assetLoader,
    this.isOnline,
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 600),
  });

  final Future<String> Function() assetLoader;
  final Future<bool> Function()? isOnline;
  final Duration loadDelay;
  final Duration saveDelay;

  final failNextLoad = ValueNotifier(false);
  final failNextSave = ValueNotifier(false);
  final emptyResponse = ValueNotifier(false);

  List<Map<String, dynamic>>? _notices;

  static final _singleNoticeRoute = RegExp(r'^/notices/([^/]+)/(read|unread)$');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final isLoad = options.method.toUpperCase() == 'GET';

    final wait = Future<void>.delayed(isLoad ? loadDelay : saveDelay);
    final online = isOnline == null || await isOnline!();
    await wait;
    if (!online) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'No internet connection',
      );
    }

    final failNext = isLoad ? failNextLoad : failNextSave;
    if (failNext.value) {
      failNext.value = false;
      return _json(500, {'error': 'mock_failure'});
    }

    final notices = _notices ??= await _loadNotices();
    final path = options.uri.path;

    if (isLoad && path == '/notices') {
      final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
      return _json(200, {
        'server_time': DateTime.now().toUtc().toIso8601String(),
        'notices': [
          if (!emptyResponse.value)
            for (final notice in notices)
              if (!unreadOnly || notice['is_read'] != true) notice,
        ],
      });
    }

    if (!isLoad && path == '/notices/read-all') {
      var updated = 0;
      for (final notice in notices) {
        if (notice['is_read'] != true) updated++;
        notice['is_read'] = true;
      }
      return _json(200, {'updated': updated});
    }

    final route = _singleNoticeRoute.firstMatch(path);
    if (!isLoad && route != null) {
      final id = route.group(1);
      final isRead = route.group(2) == 'read';
      final notice = notices.where((n) => n['id'] == id).firstOrNull;
      if (notice != null) {
        notice['is_read'] = isRead;
        return _json(200, {'id': id, 'is_read': isRead});
      }
    }

    return _json(404, {'error': 'not_found'});
  }

  Future<List<Map<String, dynamic>>> _loadNotices() async {
    final decoded = jsonDecode(await assetLoader()) as Map<String, dynamic>;
    final list = (decoded['notices'] as List).cast<Map<String, dynamic>>();
    return [for (final notice in list) Map.of(notice)];
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {
    failNextLoad.dispose();
    failNextSave.dispose();
    emptyResponse.dispose();
  }
}
