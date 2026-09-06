import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_application/data/network/api_endpoints.dart';
import 'package:flutter_application/data/network/dio_client.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum NetworkStatus {
  initial,
  checking,
  connected,
  disconnected,
  serverUnavailable,
}

class NetworkState {
  final NetworkStatus status;

  const NetworkState(this.status);
}

class NetworkCubit extends Cubit<NetworkState> {
  final Connectivity connectivity;
  final DioClient dio;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  NetworkCubit({required this.connectivity, required this.dio})
    : super(const NetworkState(NetworkStatus.initial)) {
    _subscription = connectivity.onConnectivityChanged.listen(
      (_) => checkConnection(),
    );
  }

  Future<void> checkConnection() async {
    emit(const NetworkState(NetworkStatus.checking));

    try {
      // final result = await connectivity.checkConnectivity();

      // final hasNetwork = result.any(
      //   (result) => result != ConnectivityResult.none,
      // );

      // if (!hasNetwork) {
      //   emit(const NetworkState(NetworkStatus.disconnected));
      //   return;
      // }

      try {
        final response = await dio.dio.get(ApiEndpoints.health());

        if (response.statusCode == 200) {
          emit(const NetworkState(NetworkStatus.connected));
        } else {
          emit(const NetworkState(NetworkStatus.serverUnavailable));
        }
      } catch (_) {
        emit(const NetworkState(NetworkStatus.serverUnavailable));
      }
    } catch (_) {
      emit(const NetworkState(NetworkStatus.disconnected));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
