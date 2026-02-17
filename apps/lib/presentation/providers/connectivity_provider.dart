import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connectivity_provider.g.dart';

enum ConnectivityStatus { isConnected, isDisconnected, isChecking }

@riverpod
Stream<ConnectivityStatus> connectivityStatus(Ref ref) async* {
  yield ConnectivityStatus.isChecking;

  final connectivity = Connectivity();

  await for (final List<ConnectivityResult> results
      in connectivity.onConnectivityChanged) {
    if (results.isEmpty || results.every((r) => r == ConnectivityResult.none)) {
      yield ConnectivityStatus.isDisconnected;
    } else {
      yield ConnectivityStatus.isConnected;
    }
  }
}
