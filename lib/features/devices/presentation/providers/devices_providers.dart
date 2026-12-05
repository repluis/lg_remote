// lib/features/devices/presentation/providers/devices_providers.dart
// Providers for the devices feature.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/tv_device.dart';
import '../../domain/tv_device_repository.dart';
import '../../data/local_storage_datasource.dart';
import '../../data/secure_storage_datasource.dart';
import '../../data/tv_device_repository_impl.dart';
import '../../../remote_control/data/datasources/pointer_socket_datasource.dart';
import '../../../remote_control/data/datasources/webos_socket_datasource.dart';
import '../../../remote_control/data/mappers/ssap_key_mapper.dart';
import '../../../remote_control/data/repositories/webos_remote_channel.dart';

/// Provider for SharedPreferences.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Must be overridden in main');
});

/// Provider for FlutterSecureStorage.
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

/// Provider for LocalStorageDataSource.
final localStorageDataSourceProvider = Provider<LocalStorageDataSource>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final dataSource = LocalStorageDataSource(prefs: prefs);
  ref.onDispose(dataSource.dispose);
  return dataSource;
});

/// Provider for SecureStorageDataSource.
final secureStorageDataSourceProvider = Provider<SecureStorageDataSource>((
  ref,
) {
  final storage = ref.watch(secureStorageProvider);
  return SecureStorageDataSource(storage: storage);
});

/// Provider for TvDeviceRepository.
final tvDeviceRepositoryProvider = Provider<TvDeviceRepository>((ref) {
  return TvDeviceRepositoryImpl(
    localStorage: ref.watch(localStorageDataSourceProvider),
    secureStorage: ref.watch(secureStorageDataSourceProvider),
  );
});

/// Provider for AddManualTv use case.
final addManualTvProvider = Provider<AddManualTv>((ref) {
  return AddManualTv(ref.watch(tvDeviceRepositoryProvider));
});

/// Provider for PairTv use case.
final pairTvProvider = Provider<PairTv>((ref) {
  return PairTv(ref.watch(tvDeviceRepositoryProvider));
});

/// Provider for SelectTv use case.
final selectTvProvider = Provider<SelectTv>((ref) {
  return SelectTv(ref.watch(tvDeviceRepositoryProvider));
});

/// Provider for RemoveTv use case.
final removeTvProvider = Provider<RemoveTv>((ref) {
  return RemoveTv(ref.watch(tvDeviceRepositoryProvider));
});

/// Provider for WatchSelectedTv use case.
final watchSelectedTvProvider = Provider<WatchSelectedTv>((ref) {
  return WatchSelectedTv(ref.watch(tvDeviceRepositoryProvider));
});

/// Notifier for the Add TV sheet state.
class AddTvSheetNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<void> addTv({required String ip, String? name}) async {
    state = const AsyncValue.loading();
    final addManualTv = ref.read(addManualTvProvider);
    final result = await addManualTv(ip: ip, name: name);
    state = result.fold(
      (error) => AsyncValue.error(error, StackTrace.current),
      (_) => const AsyncValue.data(null),
    );
  }

  void reset() => state = const AsyncValue.data(null);
}

/// Provider for AddTvSheet state.
final addTvSheetProvider =
    NotifierProvider<AddTvSheetNotifier, AsyncValue<void>>(
      AddTvSheetNotifier.new,
    );

/// Notifier for the PairingPage state.
class PairingNotifier extends Notifier<AsyncValue<TvDevice?>> {
  @override
  AsyncValue<TvDevice?> build() => const AsyncValue.data(null);

  Future<void> pair(String tvId) async {
    state = const AsyncValue.loading();
    final pairTv = ref.read(pairTvProvider);
    final result = await pairTv(tvId);
    state = result.fold(
      (error) => AsyncValue.error(error, StackTrace.current),
      (device) => AsyncValue.data(device),
    );
  }

  void reset() => state = const AsyncValue.data(null);
}

/// Provider for PairingPage state.
final pairingProvider =
    NotifierProvider<PairingNotifier, AsyncValue<TvDevice?>>(
      PairingNotifier.new,
    );

/// WebSocket factory used to reach the TV (overridable in tests).
final webSocketFactoryProvider = Provider<WebSocketFactory>(
  (ref) => DefaultWebSocketFactory(),
);

/// Builds a webOS channel for pairing with the TV at the given IP.
final pairingChannelFactoryProvider =
    Provider<WebOsRemoteChannel Function(String ip)>((ref) {
      final socketFactory = ref.watch(webSocketFactoryProvider);
      return (ip) {
        final socketDataSource = WebOsSocketDataSource(
          tvIp: ip,
          socketFactory: socketFactory,
        );
        return WebOsRemoteChannel(
          socketDataSource: socketDataSource,
          pointerDataSource: PointerSocketDataSource(
            webOsSocketDataSource: socketDataSource,
            socketFactory: socketFactory,
          ),
          keyMapper: const SsapKeyMapper(),
          initialClientKey: null,
        );
      };
    });
