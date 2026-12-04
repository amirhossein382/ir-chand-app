import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_application/data/network/api_endpoints.dart';
import 'package:flutter_application/data/network/dio_client.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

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
  Timer? _serverCheckTimer;

  static const Duration _serverCheckInterval = Duration(seconds: 5);

  NetworkCubit({required this.connectivity, required this.dio})
    : super(const NetworkState(NetworkStatus.initial)) {
    _subscription = connectivity.onConnectivityChanged.listen(
      (_) => checkConnection(),
    );

    checkConnection();
  }

  Future<void> checkConnection() async {
    // اگر قبلاً در حال checking هستیم، دوباره درخواست نفرست
    if (state.status == NetworkStatus.checking) {
      debugPrint("checking..");
      return;
    }

    emit(const NetworkState(NetworkStatus.checking));

    try {
      // final result = await connectivity.checkConnectivity();

      // final hasNetwork = result.any(
      //   (result) => result != ConnectivityResult.none,
      // );

      // if (!hasNetwork) {
      //   emit(const NetworkState(NetworkStatus.disconnected));

      //   _startServerCheckTimer();
      //   return;
      // }

      await _checkServer();
    } catch (_) {
      emit(const NetworkState(NetworkStatus.disconnected));

      _startServerCheckTimer();
    }
  }

  Future<void> _checkServer() async {
    try {
      final response = await dio.dio.get(ApiEndpoints.health());

      if (response.statusCode == 200) {
        emit(const NetworkState(NetworkStatus.connected));

        // سرور در دسترس است؛ دیگر polling لازم نیست
        _stopServerCheckTimer();
      } else {
        emit(const NetworkState(NetworkStatus.serverUnavailable));

        // سرور در دسترس نیست؛ هر چند ثانیه دوباره بررسی کن
        _startServerCheckTimer();
      }
    } catch (_) {
      emit(const NetworkState(NetworkStatus.serverUnavailable));

      // سرور Down است یا درخواست به آن نرسیده
      _startServerCheckTimer();
    }
  }

  void _startServerCheckTimer() {
    // اگر Timer از قبل فعال است، Timer جدید نساز
    if (_serverCheckTimer?.isActive ?? false) {
      return;
    }

    _serverCheckTimer = Timer.periodic(
      _serverCheckInterval,
      (_) => _checkServer(),
    );
  }

  void _stopServerCheckTimer() {
    _serverCheckTimer?.cancel();
    _serverCheckTimer = null;
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    _serverCheckTimer?.cancel();

    return super.close();
  }
}
