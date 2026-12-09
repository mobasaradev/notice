import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/notices/data/mock_notices_adapter.dart';
import '../../features/notices/data/notices_api.dart';
import '../../features/notices/data/notices_repository_impl.dart';
import '../../features/notices/data/read_state_local_source.dart';
import '../../features/notices/domain/notices_repository.dart';
import '../debug/debug_flags.dart';
import '../network/device_connectivity.dart';

part 'app_providers.g.dart';

/// Composition root. This is the only place that wires the data layer to the
/// domain interfaces, so screens and controllers never import `data/`.

const _mockBaseUrl = 'https://mock.notice.local';
const _noticesAsset = 'assets/mock/notices.json';

/// Overridden in `main()` once SharedPreferences has loaded.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) =>
    throw UnimplementedError('sharedPreferencesProvider must be overridden');

@Riverpod(keepAlive: true)
DebugFlags debugFlags(Ref ref) {
  final flags = DebugFlags();
  ref.onDispose(flags.dispose);
  return flags;
}

@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final dio = Dio(BaseOptions(baseUrl: _mockBaseUrl));
  dio.httpClientAdapter = MockNoticesAdapter(
    assetLoader: () => rootBundle.loadString(_noticesAsset),
    flags: ref.watch(debugFlagsProvider),
    isOnline: deviceIsOnline,
  );
  return dio;
}

@Riverpod(keepAlive: true)
NoticesRepository noticesRepository(Ref ref) => NoticesRepositoryImpl(
  NoticesApi(ref.watch(dioProvider)),
  ReadStateLocalSource(ref.watch(sharedPreferencesProvider)),
);
